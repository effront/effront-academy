import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import docsRaw from '../fixtures/docs-interno.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = docsRaw as unknown as WebLabSpec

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

const LOGIN_ANA: VirtualRequest = {
  method: 'POST',
  path: '/login',
  body: { email: 'ana@nimbus.test', password: 'ana123' }
}

describe('docs-interno WebLab', () => {
  it('IDOR: Ana le o documento confidencial do admin e conclui o objetivo', () => {
    const history = drive([
      LOGIN_ANA,
      { method: 'GET', path: '/docs/chaves-producao' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('rotacao trimestral')
    expect(completedObjectiveIds(spec.objectives, history).has('docs-idor-confidencial')).toBe(true)
  })

  it('path traversal: baixar o .env vaza o segredo e conclui o objetivo', () => {
    const history = drive([
      LOGIN_ANA,
      { method: 'GET', path: '/files/download?path=/srv/nimbus/.env' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('SESSION_SECRET')
    expect(completedObjectiveIds(spec.objectives, history).has('docs-path-traversal')).toBe(true)
  })

  it('baixar o relatorio benigno nao conclui o path traversal', () => {
    const history = drive([
      LOGIN_ANA,
      { method: 'GET', path: '/files/download?path=/srv/nimbus/relatorio.txt' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).not.toContain('SESSION_SECRET')
    expect(completedObjectiveIds(spec.objectives, history).has('docs-path-traversal')).toBe(false)
  })

  it('stored XSS: o comentario do aluno executa e conclui o objetivo', () => {
    const history = drive([
      LOGIN_ANA,
      { method: 'POST', path: '/docs/bem-vindo/comments', body: { comment: '<script>alert(1)</script>' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('<script>alert(1)</script>')
    expect(completedObjectiveIds(spec.objectives, history).has('docs-stored-xss')).toBe(true)
  })

  it('apenas abrir a pagina (comentario semeado) nao conclui o stored XSS', () => {
    const history = drive([
      LOGIN_ANA,
      { method: 'GET', path: '/docs/bem-vindo' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(completedObjectiveIds(spec.objectives, history).has('docs-stored-xss')).toBe(false)
  })
})
