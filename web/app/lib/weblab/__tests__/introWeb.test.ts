import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import introRaw from '../fixtures/intro-web.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = introRaw as unknown as WebLabSpec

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

describe('intro-web WebLab', () => {
  it('reflete o parametro de query e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/busca?q=ef-ping-42' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('ef-ping-42')
    expect(completedObjectiveIds(spec.objectives, history).has('web-param-reflexo')).toBe(true)
  })

  it('busca sem o parametro nao reflete o marcador nem conclui', () => {
    const history = drive([
      { method: 'GET', path: '/busca' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain('ef-ping-42')
    expect(completedObjectiveIds(spec.objectives, history).has('web-param-reflexo')).toBe(false)
  })

  it('login valido cria sessao, segue o redirect e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'aluno', password: 'senha123' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Área da conta')
    expect(completedObjectiveIds(spec.objectives, history).has('web-cookie-sessao')).toBe(true)
  })

  it('acesso a /conta sem login volta para o login e nao conclui', () => {
    const history = drive([
      { method: 'GET', path: '/conta' }
    ])
    expect(history[0]?.response_body).not.toContain('Área da conta')
    expect(completedObjectiveIds(spec.objectives, history).has('web-cookie-sessao')).toBe(false)
  })

  it('credenciais invalidas sao rejeitadas e nao concluem', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'aluno', password: 'errado' } }
    ])
    expect(history[0]?.status).toBe(401)
    expect(completedObjectiveIds(spec.objectives, history).has('web-cookie-sessao')).toBe(false)
  })

  it('a API devolve JSON com o produto e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/api/produtos' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_headers['Content-Type']).toBe('application/json')
    expect(history[0]?.response_body).toContain('Caderno')
    expect(completedObjectiveIds(spec.objectives, history).has('web-api-json')).toBe(true)
  })

  it('a home cita o produto mas nao conclui o objetivo de API (path pinado)', () => {
    const history = drive([
      { method: 'GET', path: '/' }
    ])
    expect(history[0]?.response_body).toContain('Caderno')
    expect(completedObjectiveIds(spec.objectives, history).has('web-api-json')).toBe(false)
  })

  it('o caminho completo conclui os tres objetivos', () => {
    const history = drive([
      { method: 'GET', path: '/busca?q=ef-ping-42' },
      { method: 'POST', path: '/login', body: { username: 'aluno', password: 'senha123' } },
      { method: 'GET', path: '/api/produtos' }
    ])
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('web-param-reflexo')).toBe(true)
    expect(done.has('web-cookie-sessao')).toBe(true)
    expect(done.has('web-api-json')).toBe(true)
  })
})
