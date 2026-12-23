<script setup lang="ts">
// Terminal do desktop retro. So liga input/output: a logica de parse e execucao
// vive em lib/weblab/terminal (pura, sem eval/Function/import, varrida pelo
// guard noExec). Roda os comandos contra o mesmo VirtualServer do WebLab pela
// funcao send injetada - nunca cria um segundo motor nem executa codigo do pack.
import { computed, nextTick, onMounted, ref } from 'vue'
import type { TerminalContext, TerminalLine, TerminalRouteInfo } from '~/lib/weblab/terminal'
import { runCommand } from '~/lib/weblab/terminal'
import type { VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  send: (req: VirtualRequest) => VirtualResponse | null
  reset: () => void
  routes: TerminalRouteInfo[]
  hostname: string
}>()

const input = ref('')
const cmdHistory = ref<string[]>([])
const focused = ref(false)
const lines = ref<TerminalLine[]>([
  { kind: 'info', text: 'WebLab Shell - terminal interativo.' },
  { kind: 'out', text: 'Digite um comando e aperte Enter. help lista os comandos.' }
])
const logRef = ref<HTMLElement | null>(null)
const inputRef = ref<HTMLInputElement | null>(null)

function focusInput(): void {
  inputRef.value?.focus()
}

const prompt = computed(() => `${whoami()}:~$`)

function whoami(): string {
  return `hacker@${props.hostname || 'weblab'}`
}

function request(method: string, path: string): VirtualResponse | null {
  return props.send({ method, path })
}

function scrollToEnd(): void {
  void nextTick(() => {
    const el = logRef.value
    if (el) el.scrollTop = el.scrollHeight
  })
}

function submit(): void {
  const raw = input.value
  input.value = ''
  const trimmed = raw.trim()
  if (!trimmed) return
  lines.value = [...lines.value, { kind: 'in', text: `${prompt.value} ${trimmed}` }]
  const ctx: TerminalContext = {
    routes: props.routes,
    history: cmdHistory.value,
    whoami: whoami(),
    request,
    reset: props.reset
  }
  const result = runCommand(trimmed, ctx)
  cmdHistory.value = [...cmdHistory.value, trimmed]
  if (result.clear) {
    lines.value = []
  } else {
    lines.value = [...lines.value, ...result.lines]
  }
  scrollToEnd()
  focusInput()
}

// nextTick: a janela (RetroWindow) foca a si mesma no mount (depois deste
// onMounted); adiar garante que o input fique com o foco, sem perder o Esc
// (o keydown borbulha do input ate a janela).
onMounted(() => {
  void nextTick(focusInput)
})
</script>

<template>
  <div
    class="ef-term"
    @click="focusInput"
  >
    <div
      ref="logRef"
      class="ef-term__log"
      aria-live="polite"
    >
      <p
        v-for="(line, index) in lines"
        :key="index"
        class="ef-term__line"
        :class="`ef-term__line--${line.kind}`"
      >
        {{ line.text }}
      </p>
    </div>
    <form
      class="ef-term__form"
      @submit.prevent="submit"
    >
      <span
        class="ef-term__prompt"
        aria-hidden="true"
      >{{ prompt }}</span>
      <label class="ef-term__field">
        <span
          class="ef-term__echo"
          aria-hidden="true"
        >{{ input }}</span>
        <span
          class="ef-term__cursor"
          :class="{ 'ef-term__cursor--idle': !focused }"
          aria-hidden="true"
        />
        <input
          ref="inputRef"
          v-model="input"
          type="text"
          class="ef-term__input"
          spellcheck="false"
          autocomplete="off"
          autocapitalize="off"
          aria-label="Linha de comando do terminal"
          @focus="focused = true"
          @blur="focused = false"
        >
      </label>
    </form>
  </div>
</template>

<style scoped>
.ef-term {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
  font-family: "Courier New", monospace;
  font-size: 12px;
  color: #c9f7df;
  background: #050a07;
}

.ef-term__log {
  flex: 1;
  min-height: 0;
  overflow: auto;
  padding: 6px 8px;
}

.ef-term__line {
  white-space: pre-wrap;
  word-break: break-word;
  line-height: 1.45;
}

.ef-term__line--in {
  color: #e9fff4;
}

.ef-term__line--out {
  color: #9ad9b8;
}

.ef-term__line--info {
  color: #58d39c;
}

.ef-term__line--err {
  color: #f1a0a0;
}

.ef-term__form {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 6px 8px;
  border-top: 1px solid #16342699;
}

.ef-term__prompt {
  color: #58d39c;
  white-space: nowrap;
}

.ef-term__field {
  position: relative;
  display: flex;
  align-items: center;
  flex: 1;
  min-width: 0;
  overflow: hidden;
  cursor: text;
}

.ef-term__echo {
  white-space: pre;
  color: #e9fff4;
}

/* Cursor de bloco estilo terminal: pisca quando o campo esta focado e fica
   aceso/esmaecido quando nao, pra sinalizar que da pra digitar. */
.ef-term__cursor {
  width: 7px;
  height: 14px;
  margin-left: 1px;
  background: #58d39c;
  animation: ef-term-blink 1.05s steps(1) infinite;
}

.ef-term__cursor--idle {
  animation: none;
  opacity: 0.45;
}

@keyframes ef-term-blink {
  0%, 50% { opacity: 1; }
  50.01%, 100% { opacity: 0; }
}

/* Input real por cima do campo, texto/caret invisiveis: ele captura a digitacao
   enquanto o echo + o cursor de bloco mostram o estado. */
.ef-term__input {
  position: absolute;
  inset: 0;
  width: 100%;
  color: transparent;
  caret-color: transparent;
  background: transparent;
  border: none;
  outline: none;
  font-family: inherit;
  font-size: inherit;
}
</style>
