import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import vazamentoRaw from '../fixtures/vazamento-dados.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = vazamentoRaw as unknown as WebLabSpec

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

describe('vazamento-dados WebLab', () => {
  it('le o .env exposto e vaza a credencial SMTP, concluindo o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/.env' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('SMTP_PASSWORD=Enviar-2024!')
    expect(completedObjectiveIds(spec.objectives, history).has('disc-env-exposto')).toBe(true)
  })

  it('forca o stacktrace verboso com formato xml e vaza o DSN interno', () => {
    const history = drive([
      { method: 'GET', path: '/relatorio?formato=xml' }
    ])
    expect(history[0]?.status).toBe(500)
    expect(history[0]?.response_body).toContain('PG::ConnectionBad')
    expect(completedObjectiveIds(spec.objectives, history).has('disc-stacktrace')).toBe(true)
  })

  it('acha o token interno no comentario HTML da pagina de status', () => {
    const history = drive([
      { method: 'GET', path: '/status' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('adm-7f3a-NAO-COMMITAR')
    expect(history[0]?.response_headers['X-Powered-By']).toBe('Rails 7.1.2')
    expect(completedObjectiveIds(spec.objectives, history).has('disc-comentario-html')).toBe(true)
  })

  it('navegacao benigna nao expoe nenhum marcador nem conclui objetivos', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/relatorio?formato=pdf' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Ana Lima')
    for (const entry of history) {
      expect(entry.response_body).not.toContain('SMTP_PASSWORD')
      expect(entry.response_body).not.toContain('PG::ConnectionBad')
      expect(entry.response_body).not.toContain('adm-7f3a-NAO-COMMITAR')
    }
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
