import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import corpRaw from '../fixtures/corp-api.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = corpRaw as unknown as WebLabSpec
const API_KEY = 'sk_live_corp_9f3a1c7d'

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

describe('corp-api WebLab', () => {
  it('a chave de API vaza no bundle estatico e conclui o objetivo de descoberta', () => {
    const history = drive([
      { method: 'GET', path: '/static/app.js' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('sk_live_')
    expect(completedObjectiveIds(spec.objectives, history).has('vazar-chave-bundle')).toBe(true)
  })

  it('a versao antiga v1 fica aberta sem autenticacao e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/api/v1/usuarios' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('v1 sem autenticacao')
    expect(history[0]?.response_body).toContain('root@corp.weblab.test')
    expect(completedObjectiveIds(spec.objectives, history).has('versao-antiga-aberta')).toBe(true)
  })

  it('reusar a chave vazada no header libera a v2 protegida e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/static/app.js' },
      { method: 'GET', path: '/api/v2/usuarios', headers: { 'X-API-Key': API_KEY } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('root@corp.weblab.test')
    expect(completedObjectiveIds(spec.objectives, history).has('reusar-chave-vazada')).toBe(true)
  })

  it('o ataque completo conclui os tres objetivos', () => {
    const history = drive([
      { method: 'GET', path: '/static/app.js' },
      { method: 'GET', path: '/api/v1/usuarios' },
      { method: 'GET', path: '/api/v2/usuarios', headers: { 'X-API-Key': API_KEY } }
    ])
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('vazar-chave-bundle')).toBe(true)
    expect(done.has('versao-antiga-aberta')).toBe(true)
    expect(done.has('reusar-chave-vazada')).toBe(true)
  })

  it('acesso benigno a v2 sem a chave e negado e nao conclui o reuso', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/api/v2/usuarios' }
    ])
    expect(history[0]?.response_body).not.toContain('sk_live_')
    expect(history[1]?.status).toBe(401)
    expect(history[1]?.response_body).not.toContain('root@corp.weblab.test')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
