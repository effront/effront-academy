import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import intranetRaw from '../fixtures/intranet-csrf.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = intranetRaw as unknown as WebLabSpec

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

describe('intranet-csrf WebLab', () => {
  it('troca de senha via GET sem token conclui o objetivo de CSRF', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'maria', password: 'maria123' } },
      { method: 'GET', path: '/conta/senha?nova=hacked' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Senha alterada via GET sem token')
    expect(completedObjectiveIds(spec.objectives, history).has('csrf-get-sem-token')).toBe(true)
  })

  it('a API reflete a Origin maliciosa e conclui o objetivo de CORS', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'maria', password: 'maria123' } },
      { method: 'GET', path: '/api/saldo', headers: { Origin: 'https://evil.example' } }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('ACESSO-CROSS-ORIGIN-LIBERADO')
    expect(completedObjectiveIds(spec.objectives, history).has('cors-origin-refletida')).toBe(true)
  })

  it('navegacao normal da conta nao dispara a troca de senha', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'maria', password: 'maria123' } },
      { method: 'GET', path: '/conta' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Minha conta')
    expect(history[1]?.response_body).not.toContain('Senha alterada via GET sem token')
    expect(completedObjectiveIds(spec.objectives, history).has('csrf-get-sem-token')).toBe(false)
  })

  it('o saldo de mesma origem nao libera acesso cross-origin', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'maria', password: 'maria123' } },
      { method: 'GET', path: '/api/saldo' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('R$ 12.400,00')
    expect(history[1]?.response_body).not.toContain('ACESSO-CROSS-ORIGIN-LIBERADO')
    expect(completedObjectiveIds(spec.objectives, history).has('cors-origin-refletida')).toBe(false)
  })

  it('credenciais invalidas sao rejeitadas e nenhum objetivo conclui', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'maria', password: 'errado' } }
    ])
    expect(history[0]?.status).toBe(401)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
