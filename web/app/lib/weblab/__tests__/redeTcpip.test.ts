import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import redeRaw from '../fixtures/rede-tcpip.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = redeRaw as unknown as WebLabSpec

// Dirige requisicoes pelo mesmo servidor e devolve o historico no formato que
// objectives.ts consome (mesmo padrao do introHttp.test).
function drive(reqs: VirtualRequest[]): TranscriptEntry[] {
  const server = new VirtualServer(spec)
  const history: TranscriptEntry[] = []
  reqs.forEach((req, i) => {
    const res = server.handle(req)
    history.push({
      id: `req-${i}`,
      method: req.method,
      path: req.path,
      status: res.status,
      request_body: req.body,
      response_headers: res.headers,
      response_body: res.body,
      timestamp: i
    })
  })
  return history
}

describe('rede-tcpip WebLab', () => {
  it('expoe portas TCP e UDP em varias camadas para o scanner', () => {
    const services = spec.site.services ?? []
    const tcp = services.filter(s => s.proto === 'tcp').map(s => s.port)
    const udp = services.filter(s => s.proto === 'udp').map(s => s.port)
    expect(tcp).toContain(80)
    expect(tcp).toContain(443)
    expect(udp).toContain(53)
    expect(udp).toContain(123)
  })

  it('a rota de camadas conclui o objetivo das camadas', () => {
    const history = drive([{ method: 'GET', path: '/camadas' }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('CAMADAS-TCPIP-4A1F')
    expect(completedObjectiveIds(spec.objectives, history).has('tcpip-camadas')).toBe(true)
  })

  it('a home nao reflete o marcador e nao conclui o objetivo', () => {
    const history = drive([{ method: 'GET', path: '/' }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain('CAMADAS-TCPIP-4A1F')
    expect(completedObjectiveIds(spec.objectives, history).has('tcpip-camadas')).toBe(false)
  })

  it('o caminho completo conclui os tres objetivos', () => {
    const history = drive([
      { method: 'GET', path: '/camadas' },
      { method: 'GET', path: '/portas' },
      { method: 'GET', path: '/tcp-vs-udp' }
    ])
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('tcpip-camadas')).toBe(true)
    expect(done.has('tcpip-portas')).toBe(true)
    expect(done.has('tcpip-tcp-udp')).toBe(true)
  })
})
