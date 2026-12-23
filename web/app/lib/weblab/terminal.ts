// Logica pura do TerminalApp do desktop retro. Vive em lib/weblab e por isso e
// varrida pelo guard anti-execucao (noExec): aqui NUNCA ha eval/Function/import
// dinamico. Os comandos rodam contra o mesmo VirtualServer do WebLab, atraves
// de um contexto injetado (request/reset), nunca executando codigo do pack.

import type { VirtualResponse } from './types'

export type TerminalLineKind = 'in' | 'out' | 'err' | 'info'

export interface TerminalLine {
  kind: TerminalLineKind
  text: string
}

export interface TerminalRouteInfo {
  methods: string[]
  path: string
}

// Contexto injetado pelo componente: liga o terminal ao motor sem acopla-lo a
// Vue nem ao VirtualServer concreto (facil de testar com um fake/fixture).
export interface TerminalContext {
  routes: TerminalRouteInfo[]
  history: string[]
  whoami: string
  request: (method: string, path: string) => VirtualResponse | null
  reset: () => void
}

export interface TerminalResult {
  lines: TerminalLine[]
  // Pede ao componente para limpar a tela (clear).
  clear?: boolean
  // Sinaliza que o laboratorio foi reiniciado (reiniciar).
  reset?: boolean
}

type Handler = (args: string[], ctx: TerminalContext) => TerminalResult

const HELP_LINES: string[] = [
  'Comandos disponiveis:',
  '  help           mostra esta ajuda',
  '  ls             lista as rotas do site',
  '  get <path>     faz GET numa rota (ex: get /orders/1001)',
  '  curl <path>    igual a get',
  '  history        requisicoes feitas nesta sessao',
  '  whoami         usuario atual do shell',
  '  clear          limpa a tela',
  '  reiniciar      reinicia o laboratorio'
]

export function parseCommand(input: string): { cmd: string, args: string[] } {
  const parts = input.trim().split(/\s+/).filter(Boolean)
  const cmd = (parts[0] ?? '').toLowerCase()
  return { cmd, args: parts.slice(1) }
}

function helpCmd(): TerminalResult {
  return { lines: HELP_LINES.map(text => ({ kind: 'info', text })) }
}

function lsCmd(_args: string[], ctx: TerminalContext): TerminalResult {
  if (!ctx.routes.length) return { lines: [{ kind: 'info', text: '(nenhuma rota no spec)' }] }
  const lines = ctx.routes.map<TerminalLine>(route => ({
    kind: 'out',
    text: `${route.methods.join('|').padEnd(14)} ${route.path}`
  }))
  return { lines }
}

function httpCmd(args: string[], ctx: TerminalContext): TerminalResult {
  const path = args[0]
  if (!path) return { lines: [{ kind: 'err', text: 'uso: get <path>' }] }
  const res = ctx.request('GET', path)
  if (!res) return { lines: [{ kind: 'err', text: 'motor indisponivel' }] }
  const lines: TerminalLine[] = [{ kind: 'info', text: `HTTP ${res.status}` }]
  const location = res.headers.Location
  if (location) lines.push({ kind: 'info', text: `Location: ${location}` })
  for (const line of res.body.split('\n')) lines.push({ kind: 'out', text: line })
  return { lines }
}

function historyCmd(_args: string[], ctx: TerminalContext): TerminalResult {
  if (!ctx.history.length) return { lines: [{ kind: 'info', text: '(historico vazio)' }] }
  const lines = ctx.history.map<TerminalLine>((entry, index) => ({
    kind: 'out',
    text: `${index + 1}  ${entry}`
  }))
  return { lines }
}

function whoamiCmd(_args: string[], ctx: TerminalContext): TerminalResult {
  return { lines: [{ kind: 'out', text: ctx.whoami }] }
}

function clearCmd(): TerminalResult {
  return { lines: [], clear: true }
}

function resetCmd(_args: string[], ctx: TerminalContext): TerminalResult {
  ctx.reset()
  return { lines: [{ kind: 'info', text: 'Laboratorio reiniciado.' }], reset: true }
}

const HANDLERS = new Map<string, Handler>([
  ['help', helpCmd],
  ['ls', lsCmd],
  ['get', httpCmd],
  ['curl', httpCmd],
  ['history', historyCmd],
  ['whoami', whoamiCmd],
  ['clear', clearCmd],
  ['reiniciar', resetCmd]
])

// Entrada unica: recebe a linha digitada e devolve as linhas de saida. Nunca
// avalia a string - so despacha por um Map fechado de comandos conhecidos.
export function runCommand(input: string, ctx: TerminalContext): TerminalResult {
  const { cmd, args } = parseCommand(input)
  if (!cmd) return { lines: [] }
  const handler = HANDLERS.get(cmd)
  if (!handler) {
    return { lines: [{ kind: 'err', text: `comando nao encontrado: ${cmd} (digite help)` }] }
  }
  return handler(args, ctx)
}
