// Logica pura do IntruderApp do desktop retro. Vive em lib/weblab e por isso e
// varrida pelo guard anti-execucao (noExec): NUNCA ha eval/Function/import
// dinamico. So monta variacoes de uma requisicao base trocando um marcador por
// cada payload de uma lista e dispara pelo mesmo VirtualServer (funcao send
// injetada), comparando os resultados para destacar anomalias.

import type { VirtualRequest, VirtualResponse } from './types'

export interface IntruderConfig {
  method: string
  // path pode conter o marcador (ex: "/orders/MARK").
  path: string
  // valores do corpo podem conter o marcador.
  body?: Record<string, string>
  // marcador de posicao a trocar por cada payload (ex: "§" ou "MARK").
  marker: string
  payloads: string[]
}

// Teto de payloads por execucao. So bate no VirtualServer em memoria (sem rede),
// mas uma lista enorme congelaria a aba; cortamos e avisamos na UI.
export const INTRUDER_MAX_PAYLOADS = 500

export interface IntruderResult {
  payload: string
  status: number
  length: number
  // true quando a assinatura (status:length) diverge da maioria - a anomalia que
  // costuma indicar o payload que "passou" (ex: bypass que devolve 200).
  match: boolean
}

function replaceAll(text: string, marker: string, payload: string): string {
  if (!marker) return text
  return text.split(marker).join(payload)
}

function buildRequest(config: IntruderConfig, payload: string): VirtualRequest {
  const path = replaceAll(config.path, config.marker, payload)
  if (!config.body) return { method: config.method, path }
  const body = Object.fromEntries(
    Object.entries(config.body).map(([key, value]) => [key, replaceAll(value, config.marker, payload)])
  )
  return { method: config.method, path, body }
}

function signature(status: number, length: number): string {
  return `${status}:${length}`
}

// Assinatura (status:length) mais frequente da amostra; o que divergir dela e
// marcado como match (anomalia).
function modalSignature(rows: Array<{ status: number, length: number }>): string {
  const counts = new Map<string, number>()
  for (const row of rows) {
    const key = signature(row.status, row.length)
    counts.set(key, (counts.get(key) ?? 0) + 1)
  }
  let best = ''
  let bestCount = -1
  for (const [key, count] of counts) {
    if (count > bestCount) {
      best = key
      bestCount = count
    }
  }
  return best
}

export function runIntruder(
  config: IntruderConfig,
  send: (req: VirtualRequest) => VirtualResponse | null
): IntruderResult[] {
  const payloads = config.payloads.slice(0, INTRUDER_MAX_PAYLOADS)
  const raw = payloads.map((payload) => {
    const res = send(buildRequest(config, payload))
    return { payload, status: res?.status ?? 0, length: res?.body.length ?? 0 }
  })
  const modal = modalSignature(raw)
  return raw.map(row => ({
    ...row,
    match: raw.length > 1 && signature(row.status, row.length) !== modal
  }))
}
