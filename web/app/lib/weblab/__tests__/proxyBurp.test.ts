import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import proxyRaw from '../fixtures/proxy-burp.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = proxyRaw as unknown as WebLabSpec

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

describe('proxy-burp WebLab', () => {
  it('adulterar o preco no POST /comprar conclui o objetivo de tampering', () => {
    const history = drive([
      { method: 'POST', path: '/comprar', body: { item: 'plano-pro', preco: '1.00' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('PEDIDO_ADULTERADO_OK')
    expect(completedObjectiveIds(spec.objectives, history).has('burp-tamper-preco')).toBe(true)
  })

  it('o codigo de cupom correto conclui o objetivo do Intruder', () => {
    const history = drive([
      { method: 'GET', path: '/resgate?codigo=137' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('CUPOM_PREMIADO')
    expect(completedObjectiveIds(spec.objectives, history).has('burp-intruder-cupom')).toBe(true)
  })

  it('o token admin forjado em base64 conclui o objetivo do Decoder', () => {
    const history = drive([
      { method: 'GET', path: '/admin?token=YWRtaW4=' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('PAINEL_ADMIN_LIBERADO')
    expect(completedObjectiveIds(spec.objectives, history).has('burp-decoder-token')).toBe(true)
  })

  it('o usuario que existe responde diferente e conclui o objetivo do Comparer', () => {
    const history = drive([
      { method: 'POST', path: '/recuperar', body: { usuario: 'admin' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('USUARIO_CONFIRMADO_ENUM')
    expect(completedObjectiveIds(spec.objectives, history).has('burp-comparer-enum')).toBe(true)
  })

  it('os caminhos benignos nao concluem nenhum objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'POST', path: '/comprar', body: { item: 'plano-pro', preco: '499.90' } },
      { method: 'GET', path: '/resgate?codigo=111' },
      { method: 'GET', path: '/admin?token=dXN1YXJpbw==' },
      { method: 'POST', path: '/recuperar', body: { usuario: 'fulano-inexistente' } }
    ])
    expect(history[1]?.response_body).not.toContain('PEDIDO_ADULTERADO_OK')
    expect(history[2]?.response_body).not.toContain('CUPOM_PREMIADO')
    expect(history[3]?.response_body).not.toContain('PAINEL_ADMIN_LIBERADO')
    expect(history[4]?.response_body).not.toContain('USUARIO_CONFIRMADO_ENUM')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
