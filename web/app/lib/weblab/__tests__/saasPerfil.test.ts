import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import saasRaw from '../fixtures/saas-perfil.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = saasRaw as unknown as WebLabSpec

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

describe('saas-perfil WebLab', () => {
  it('mass assignment grava role=admin e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } },
      { method: 'POST', path: '/perfil', body: { nome: 'Joao Lima', role: 'admin' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Papel atual: admin')
    expect(completedObjectiveIds(spec.objectives, history).has('mass-assign-role')).toBe(true)
  })

  it('escalada permite abrir o painel administrativo e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } },
      { method: 'POST', path: '/perfil', body: { nome: 'Joao Lima', role: 'admin' } },
      { method: 'GET', path: '/admin' }
    ])
    expect(history[2]?.status).toBe(200)
    expect(history[2]?.response_body).toContain('Painel de administracao')
    expect(completedObjectiveIds(spec.objectives, history).has('admin-access')).toBe(true)
  })

  it('atualizacao benigna de perfil mantem o papel comum e nao conclui objetivos', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } },
      { method: 'POST', path: '/perfil', body: { nome: 'Joao Lima' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Papel atual: cliente')
    expect(history[1]?.response_body).not.toContain('Papel atual: admin')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('admin sem escalada previa e negado e nao conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } },
      { method: 'GET', path: '/admin' }
    ])
    expect(history[1]?.status).toBe(403)
    expect(history[1]?.response_body).not.toContain('Painel de administracao')
    expect(completedObjectiveIds(spec.objectives, history).has('admin-access')).toBe(false)
  })

  it('credenciais invalidas sao rejeitadas', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'errado' } }
    ])
    expect(history[0]?.status).toBe(401)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
