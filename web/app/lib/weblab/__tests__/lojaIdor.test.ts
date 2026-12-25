import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import lojaRaw from '../fixtures/loja-idor.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = lojaRaw as unknown as WebLabSpec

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

const LOGIN_BRUNO: VirtualRequest = {
  method: 'POST',
  path: '/login',
  body: { email: 'bruno@loja.test', password: 'bruno123' }
}

describe('loja-idor WebLab', () => {
  it('acessar o pedido 1001 (da Ana) logado como Bruno conclui o IDOR', () => {
    const history = drive([
      LOGIN_BRUNO,
      { method: 'GET', path: '/orders/1001' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Notebook Pro 14')
    expect(completedObjectiveIds(spec.objectives, history).has('idor-order-access')).toBe(true)
  })

  it('acessar o proprio pedido (2001) nao conclui o objetivo', () => {
    const history = drive([
      LOGIN_BRUNO,
      { method: 'GET', path: '/orders/2001' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Teclado mecanico')
    expect(history[1]?.response_body).not.toContain('Notebook Pro 14')
    expect(completedObjectiveIds(spec.objectives, history).has('idor-order-access')).toBe(false)
  })

  it('a lista de pedidos de Bruno nao expoe o pedido da Ana', () => {
    const history = drive([
      LOGIN_BRUNO,
      { method: 'GET', path: '/orders' }
    ])
    expect(history[1]?.response_body).toContain('Teclado mecanico')
    expect(history[1]?.response_body).not.toContain('Notebook Pro 14')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
