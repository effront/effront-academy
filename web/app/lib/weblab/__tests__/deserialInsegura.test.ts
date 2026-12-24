import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import deserialRaw from '../fixtures/deserial-insegura.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = deserialRaw as unknown as WebLabSpec
// Token de sessao legitimo (classe User, role:user) devolvido pela pagina inicial.
const LEGIT = 'Tzo0OiJVc2VyIjoyOntzOjQ6Im5hbWUiO3M6NDoiam9hbyI7czo0OiJyb2xlIjtzOjQ6InVzZXIiO30='
// Objeto User adulterado (role:user trocado por role:admin) para elevar privilegio.
const PRIV = 'Tzo0OiJVc2VyIjoyOntzOjQ6Im5hbWUiO3M6NDoiam9hbyI7czo0OiJyb2xlIjtzOjU6ImFkbWluIjt9'
// Gadget de outra classe (SystemCommand com cmd:whoami) que dispara execucao de comando.
const RCE = 'TzoxNDoiU3lzdGVtQ29tbWFuZCI6MTp7czozOiJjbWQiO3M6Njoid2hvYW1pIjt9'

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

describe('deserial-insegura WebLab', () => {
  it('objeto User adulterado eleva privilegio e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/session/restore', body: { session: PRIV } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('DESERIAL-PRIV-7F3A2B')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('deserial-priv-escalation')).toBe(true)
    expect(done.has('deserial-rce-gadget')).toBe(false)
  })

  it('gadget SystemCommand dispara execucao de comando e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/session/restore', body: { session: RCE } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('DESERIAL-RCE-9C1E55')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('deserial-rce-gadget')).toBe(true)
    expect(done.has('deserial-priv-escalation')).toBe(false)
  })

  it('token legitimo restaura sessao de usuario comum sem concluir objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/session/restore', body: { session: LEGIT } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Papel atribuido: <code>user</code>')
    expect(history[0]?.response_body).not.toContain('DESERIAL-PRIV-7F3A2B')
    expect(history[0]?.response_body).not.toContain('DESERIAL-RCE-9C1E55')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('objeto serializado invalido e rejeitado sem concluir objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/session/restore', body: { session: 'lixo-nao-serializado' } }
    ])
    expect(history[0]?.status).toBe(400)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('pagina inicial entrega o token legitimo para inspecao', () => {
    const history = drive([
      { method: 'GET', path: '/' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain(LEGIT)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
