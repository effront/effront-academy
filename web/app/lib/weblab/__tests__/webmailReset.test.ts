import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import webmailRaw from '../fixtures/webmail-reset.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = webmailRaw as unknown as WebLabSpec

// Dirige uma sequencia de requisicoes pelo mesmo servidor (cookie jar e tabelas
// compartilhados entre handle()) e devolve o historico que objectives.ts consome.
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

describe('webmail-reset WebLab', () => {
  it('pedir o proprio reset revela o token sequencial e conclui o objetivo de descoberta', () => {
    const history = drive([
      { method: 'POST', path: '/esqueci-senha', body: { usuario: 'wiener' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Seu token de redefinicao: R1000')
    expect(completedObjectiveIds(spec.objectives, history).has('descobrir-padrao-token')).toBe(true)
  })

  it('usar o token previsivel da vitima redefine a senha de carlos e conclui o ato', () => {
    const history = drive([
      { method: 'POST', path: '/esqueci-senha', body: { usuario: 'wiener' } },
      { method: 'POST', path: '/redefinir', body: { token: 'R1001', nova: 'dominado' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Senha de carlos redefinida')
    expect(completedObjectiveIds(spec.objectives, history).has('ato-token-previsivel')).toBe(true)
  })

  it('usar o proprio token no proprio fluxo NAO conclui o ato contra a vitima', () => {
    const history = drive([
      { method: 'POST', path: '/esqueci-senha', body: { usuario: 'wiener' } },
      { method: 'POST', path: '/redefinir', body: { token: 'R1000', nova: 'minha-nova' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Senha de wiener redefinida')
    expect(history[1]?.response_body).not.toContain('Senha de carlos redefinida')
    expect(completedObjectiveIds(spec.objectives, history).has('ato-token-previsivel')).toBe(false)
  })

  it('pedir reset de usuario inexistente nao revela token e nao conclui a descoberta', () => {
    const history = drive([
      { method: 'POST', path: '/esqueci-senha', body: { usuario: 'ninguem' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Usuario sem pedido de reset ativo')
    expect(history[0]?.response_body).not.toContain('Seu token de redefinicao')
    expect(completedObjectiveIds(spec.objectives, history).has('descobrir-padrao-token')).toBe(false)
  })

  it('token inexistente no redefinir retorna 400 e nao conclui o ato', () => {
    const history = drive([
      { method: 'POST', path: '/redefinir', body: { token: 'R9999', nova: 'x' } }
    ])
    expect(history[0]?.status).toBe(400)
    expect(history[0]?.response_body).toContain('Token invalido ou expirado')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
