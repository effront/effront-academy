import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import portalRaw from '../fixtures/portal-rh.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = portalRaw as unknown as WebLabSpec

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

describe('portal-rh WebLab', () => {
  it('enumeracao de usuario distingue conta inexistente e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'fantasma', password: 'x' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Usuario nao cadastrado')
    expect(completedObjectiveIds(spec.objectives, history).has('enum-usuario')).toBe(true)
  })

  it('senha errada para usuario existente nao conclui a enumeracao', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'errada' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Senha incorreta')
    expect(history[0]?.response_body).not.toContain('Usuario nao cadastrado')
    expect(completedObjectiveIds(spec.objectives, history).has('enum-usuario')).toBe(false)
  })

  it('pular a etapa do desafio grava a senha e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } },
      { method: 'POST', path: '/trocar-senha', body: { step: '2', nova: 'hacked' } }
    ])
    expect(history[0]?.response_body).toContain('Painel do colaborador')
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Senha redefinida sem resolver o desafio')
    expect(completedObjectiveIds(spec.objectives, history).has('workflow-skip')).toBe(true)
  })

  it('o fluxo correto (passo 1) pede o desafio e nao conclui o bypass', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } },
      { method: 'POST', path: '/trocar-senha', body: { step: '1' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Resolva o desafio de seguranca')
    expect(history[1]?.response_body).not.toContain('Senha redefinida sem resolver o desafio')
    expect(completedObjectiveIds(spec.objectives, history).has('workflow-skip')).toBe(false)
  })

  it('login valido autentica sem acionar nenhum marcador de ataque', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Painel do colaborador')
    expect(history[0]?.response_body).not.toContain('Usuario nao cadastrado')
    expect(history[0]?.response_body).not.toContain('Senha redefinida sem resolver o desafio')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
