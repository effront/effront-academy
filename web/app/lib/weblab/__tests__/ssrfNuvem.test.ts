import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import ssrfRaw from '../fixtures/ssrf-nuvem.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = ssrfRaw as unknown as WebLabSpec
const METADATA_URL = 'http://169.254.169.254/latest/meta-data/iam/security-credentials/console-operador'
const DECIMAL_URL = 'http://2130706433/admin'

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

const LOGIN: VirtualRequest = { method: 'POST', path: '/login', body: { email: 'ops@nuvem.test', password: 'ops123' } }

describe('ssrf-nuvem WebLab', () => {
  it('SSRF no metadata da nuvem vaza as credenciais e conclui o objetivo', () => {
    const history = drive([
      LOGIN,
      { method: 'POST', path: '/preview', body: { url: METADATA_URL } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('ASIAZZEXEMPLOFALSOSSRF')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('ssrf-metadata')).toBe(true)
    // marcador mutuamente exclusivo: o caminho do metadata nao conclui o bypass.
    expect(done.has('ssrf-bypass-ip')).toBe(false)
  })

  it('bypass do filtro por notacao decimal entrega o painel interno e conclui o objetivo', () => {
    const history = drive([
      LOGIN,
      { method: 'POST', path: '/preview', body: { url: DECIMAL_URL } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('chave-mestra-interna')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('ssrf-bypass-ip')).toBe(true)
    // marcador mutuamente exclusivo: o caminho do bypass nao conclui o metadata.
    expect(done.has('ssrf-metadata')).toBe(false)
  })

  it('loopback literal e bloqueado pelo filtro e nao conclui o bypass', () => {
    const history = drive([
      LOGIN,
      { method: 'POST', path: '/preview', body: { url: 'http://127.0.0.1/admin' } },
      { method: 'POST', path: '/preview', body: { url: 'http://localhost/admin' } }
    ])
    expect(history[1]?.status).toBe(403)
    expect(history[1]?.response_body).not.toContain('chave-mestra-interna')
    expect(history[2]?.status).toBe(403)
    expect(history[2]?.response_body).not.toContain('chave-mestra-interna')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('preview de URL externa benigna nao vaza nenhum marcador e nao conclui objetivos', () => {
    const history = drive([
      LOGIN,
      { method: 'POST', path: '/preview', body: { url: 'https://exemplo.test/imagem.png' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('preview do link')
    expect(history[1]?.response_body).not.toContain('ASIAZZEXEMPLOFALSOSSRF')
    expect(history[1]?.response_body).not.toContain('chave-mestra-interna')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('login valido chega ao painel sem nenhum marcador sensivel', () => {
    const history = drive([LOGIN])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Console Nuvem')
    expect(history[0]?.response_body).not.toContain('ASIAZZEXEMPLOFALSOSSRF')
    expect(history[0]?.response_body).not.toContain('chave-mestra-interna')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('credenciais invalidas sao rejeitadas e nao concluem objetivos', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { email: 'ops@nuvem.test', password: 'errado' } }
    ])
    expect(history[0]?.status).toBe(401)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
