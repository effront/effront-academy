import type { WebLabService } from './types'

// Scanner de portas/servicos do WebLab, no estilo do OhmZ da Effront (network
// scanner). Aqui NAO roda o binario Zig nem toca a rede: o motor e HTTP em
// memoria, sem portas reais. Isto e so a logica pura que normaliza/ordena os
// servicos declarados no fixture (ou um padrao derivado do host) para o app de
// scan renderizar. Vive em lib/weblab e por isso e varrido pelo noExec.

export type ScanState = 'open' | 'closed' | 'filtered'

export interface ScanRow {
  port: number
  proto: string
  service: string
  state: ScanState
  banner: string
}

// Servico padrao quando o fixture nao declara nada: um alvo web expoe HTTP/HTTPS.
export function defaultServices(host: string): ScanRow[] {
  const name = host || 'web'
  return [
    { port: 80, proto: 'tcp', service: 'http', state: 'open', banner: `${name} (HTTP)` },
    { port: 443, proto: 'tcp', service: 'https', state: 'open', banner: `${name} (TLS)` }
  ]
}

// Normaliza um servico declarado, preenchendo defaults de campos ausentes.
export function normalizeService(svc: WebLabService): ScanRow {
  const state: ScanState = svc.state ?? 'open'
  return {
    port: svc.port,
    proto: svc.proto ?? 'tcp',
    service: svc.service ?? '-',
    state,
    banner: svc.banner ?? ''
  }
}

// Resolve a lista final de servicos para o scanner: usa os declarados (se houver)
// ou o padrao do host, sempre ordenada por porta.
export function resolveServices(host: string, declared?: WebLabService[]): ScanRow[] {
  const rows = declared && declared.length
    ? declared.map(normalizeService)
    : defaultServices(host)
  return [...rows].sort((a, b) => a.port - b.port)
}
