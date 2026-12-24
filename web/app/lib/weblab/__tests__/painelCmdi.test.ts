import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import painelRaw from '../fixtures/painel-cmdi.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = painelRaw as unknown as WebLabSpec
const PAYLOAD_PASSWD = '8.8.8.8; cat /etc/passwd'
const PAYLOAD_ID = '8.8.8.8 && id'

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

describe('painel-cmdi WebLab', () => {
  it('injecao com ; vaza o /etc/passwd e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/ping', body: { host: PAYLOAD_PASSWD } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('root:x:0:0:')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('cmdi-leak-passwd')).toBe(true)
    // Marcadores mutuamente exclusivos: o payload do passwd nao dispara o do id.
    expect(done.has('cmdi-exec-id')).toBe(false)
  })

  it('injecao com && executa id como root e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/ping', body: { host: PAYLOAD_ID } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('uid=0(root)')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('cmdi-exec-id')).toBe(true)
    expect(done.has('cmdi-leak-passwd')).toBe(false)
  })

  it('ping benigno responde estatisticas e nao conclui nenhum objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/ping', body: { host: '8.8.8.8' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('pacotes transmitidos')
    expect(history[0]?.response_body).not.toContain('root:x:0:0:')
    expect(history[0]?.response_body).not.toContain('uid=0(root)')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('a pagina inicial expoe o formulario de diagnostico sem vazar nada', () => {
    const history = drive([
      { method: 'GET', path: '/' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Ferramenta de diagnostico')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
