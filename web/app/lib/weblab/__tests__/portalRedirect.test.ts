import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import portalRaw from '../fixtures/portal-redirect.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = portalRaw as unknown as WebLabSpec
const EXTERNAL = 'https://evil.example/login'
const INTERNAL = '/painel'

// Dirige uma sequencia de requisicoes pelo mesmo servidor (cookie jar
// compartilhado) e devolve o historico no formato que objectives.ts consome.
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

describe('portal-redirect WebLab', () => {
  it('destino externo reflete a URL de atacante e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: `/sair?url=${EXTERNAL}` }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Redirecionando para https://evil')
    expect(history[0]?.response_body).toContain(EXTERNAL)
    expect(completedObjectiveIds(spec.objectives, history).has('open-redirect-externo')).toBe(true)
  })

  it('destino interno relativo nao casa o marcador e nao conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: `/sair?url=${INTERNAL}` }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Redirecionando para /painel')
    expect(history[0]?.response_body).not.toContain('Redirecionando para https://evil')
    expect(completedObjectiveIds(spec.objectives, history).has('open-redirect-externo')).toBe(false)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('portal e painel internos carregam sem acionar a vuln', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/painel' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Portal Effront')
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Painel do parceiro')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
