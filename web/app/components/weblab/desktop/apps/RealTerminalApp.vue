<script setup lang="ts">
// Terminal REAL do desktop: xterm.js sobre um WebSocket que o servidor do Nuxt
// (Nitro) faz proxy ate um PTY num container do lab-orchestrator. Diferente do
// TerminalApp simulado (que roda contra o motor em memoria), aqui a entrada/saida
// e de um shell de verdade. Protocolo no fio: frames BINARIOS = stdin/stdout do
// terminal; frame de TEXTO JSON { type:"resize", cols, rows } = controle.
// xterm so existe no cliente, entao a montagem toda vive no onMounted.
import type { FitAddon as FitAddonType } from '@xterm/addon-fit'
import type { Terminal as TerminalType } from '@xterm/xterm'
import { onBeforeUnmount, onMounted, ref } from 'vue'

type ConnState = 'connecting' | 'open' | 'closed' | 'error'

const props = defineProps<{
  // Caminho (mesma origem) da rota de proxy ws do Nitro, ex: /labs/ab12/terminal
  wsPath: string
}>()

const emit = defineEmits<{ state: [value: ConnState] }>()

const host = ref<HTMLElement | null>(null)
const state = ref<ConnState>('connecting')

let term: TerminalType | null = null
let fit: FitAddonType | null = null
let socket: WebSocket | null = null
let resizeObs: ResizeObserver | null = null
let disposed = false
let keepAlive: ReturnType<typeof setInterval> | null = null
let reconnectTimer: ReturnType<typeof setTimeout> | null = null
let stableTimer: ReturnType<typeof setTimeout> | null = null
let reconnectAttempts = 0

const KEEPALIVE_MS = 30000
const STABLE_MS = 5000
const MAX_RECONNECT = 5

const STATE_LABEL: Record<ConnState, string> = {
  connecting: 'conectando...',
  open: 'conectado',
  closed: 'sessao encerrada',
  error: 'falha de conexao'
}

function setState(value: ConnState): void {
  state.value = value
  emit('state', value)
}

function resolveWsUrl(): string {
  const proto = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  return `${proto}//${window.location.host}${props.wsPath}`
}

// Protocolo no fio: todo frame cliente->servidor e BINARIO, prefixado por 1 byte
// de tipo (0 = stdin, 1 = controle JSON). O proxy do Nitro (crossws) nao preserva
// a distincao texto-vs-binario do WebSocket, entao o tipo viaja dentro do payload.
function sendFrame(op: number, text: string): void {
  if (socket?.readyState !== WebSocket.OPEN) return
  const body = new TextEncoder().encode(text)
  const frame = new Uint8Array(body.length + 1)
  frame[0] = op
  frame.set(body, 1)
  socket.send(frame)
}

function sendResize(): void {
  if (socket?.readyState === WebSocket.OPEN && term) {
    sendFrame(1, JSON.stringify({ type: 'resize', cols: term.cols, rows: term.rows }))
  }
}

function fitAndResize(): void {
  try {
    fit?.fit()
    sendResize()
  } catch {
    // fit falha se o container ainda nao tem tamanho; proxima observacao reajusta
  }
}

function stopKeepAlive(): void {
  if (keepAlive !== null) {
    clearInterval(keepAlive)
    keepAlive = null
  }
}

// Mantem o websocket aquecido: sem trafego, um proxy no caminho (nginx) derruba a
// conexao por idle. Um resize periodico (mesmo tamanho) gera trafego sem efeito
// visivel no terminal.
function startKeepAlive(): void {
  stopKeepAlive()
  keepAlive = setInterval(sendResize, KEEPALIVE_MS)
}

function clearTimers(): void {
  stopKeepAlive()
  if (reconnectTimer !== null) {
    clearTimeout(reconnectTimer)
    reconnectTimer = null
  }
  if (stableTimer !== null) {
    clearTimeout(stableTimer)
    stableTimer = null
  }
}

function scheduleReconnect(): void {
  reconnectAttempts += 1
  const delay = Math.min(1000 * 2 ** (reconnectAttempts - 1), 10000)
  setState('connecting')
  term?.write(`\r\n\x1b[90m-- conexao perdida, reconectando (${reconnectAttempts}/${MAX_RECONNECT})... --\x1b[0m\r\n`)
  reconnectTimer = setTimeout(connect, delay)
}

function handleClose(): void {
  clearTimers()
  socket = null
  if (disposed) return
  if (reconnectAttempts >= MAX_RECONNECT) {
    setState('closed')
    term?.write('\r\n\x1b[90m-- sessao encerrada --\x1b[0m\r\n')
    return
  }
  scheduleReconnect()
}

function connect(): void {
  const ws = new WebSocket(resolveWsUrl())
  ws.binaryType = 'arraybuffer'
  socket = ws

  ws.onopen = () => {
    setState('open')
    sendResize()
    startKeepAlive()
    term?.focus()
    // So considera a conexao estavel (e zera o contador de tentativas) apos
    // alguns segundos no ar, pra nao entrar em loop quando a sessao ja morreu
    // (abre e fecha na hora).
    stableTimer = setTimeout(() => {
      reconnectAttempts = 0
    }, STABLE_MS)
  }
  ws.onmessage = (ev: MessageEvent) => {
    if (ev.data instanceof ArrayBuffer) {
      term?.write(new Uint8Array(ev.data))
    } else if (typeof ev.data === 'string') {
      term?.write(ev.data)
    }
  }
  ws.onerror = () => {
    setState('error')
  }
  ws.onclose = handleClose
}

async function boot(): Promise<void> {
  const [{ Terminal }, { FitAddon }] = await Promise.all([
    import('@xterm/xterm'),
    import('@xterm/addon-fit')
  ])
  if (disposed || !host.value) return

  term = new Terminal({
    cursorBlink: true,
    convertEol: false,
    fontFamily: '"Courier New", monospace',
    fontSize: 13,
    scrollback: 2000,
    theme: {
      background: '#050a07',
      foreground: '#c9f7df',
      cursor: '#58d39c',
      selectionBackground: '#16553a'
    }
  })
  fit = new FitAddon()
  term.loadAddon(fit)
  term.open(host.value)
  fitAndResize()

  term.onData((data: string) => {
    sendFrame(0, data)
  })

  resizeObs = new ResizeObserver(() => {
    fitAndResize()
  })
  resizeObs.observe(host.value)

  connect()
}

onMounted(() => {
  boot().catch(() => {
    setState('error')
  })
})

onBeforeUnmount(() => {
  disposed = true
  clearTimers()
  resizeObs?.disconnect()
  socket?.close()
  term?.dispose()
})
</script>

<template>
  <div class="ef-rterm">
    <div
      class="ef-rterm__bar"
      :class="`ef-rterm__bar--${state}`"
    >
      <span class="ef-rterm__dot" />
      {{ STATE_LABEL[state] }}
    </div>
    <div
      ref="host"
      class="ef-rterm__screen"
    />
  </div>
</template>

<style scoped>
.ef-rterm {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
  background: #050a07;
}

.ef-rterm__bar {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 3px 8px;
  font-family: "Courier New", monospace;
  font-size: 11px;
  color: #9ad9b8;
  border-bottom: 1px solid #16342699;
}

.ef-rterm__dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #d8a24a;
}

.ef-rterm__bar--open .ef-rterm__dot {
  background: #58d39c;
}

.ef-rterm__bar--closed .ef-rterm__dot,
.ef-rterm__bar--error .ef-rterm__dot {
  background: #f1a0a0;
}

.ef-rterm__screen {
  flex: 1;
  min-height: 0;
  padding: 4px 6px;
}
</style>
