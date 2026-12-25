import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import introRaw from '../fixtures/intro-http.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = introRaw as unknown as WebLabSpec

// Dirige uma sequencia de requisicoes pelo mesmo servidor e devolve o historico
// no formato que objectives.ts consome. O motor segue redirects internamente,
// entao o status e o corpo gravados sao os FINAIS, mas metodo e path ficam os
// ORIGINAIS da requisicao enviada.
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

describe('intro-http WebLab', () => {
  it('um GET simples devolve 200 com cabecalhos e marcador no corpo', () => {
    const history = drive([
      { method: 'GET', path: '/boas-vindas' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_headers.Server).toBe('nginx/1.25.3')
    expect(history[0]?.response_body).toContain('HTTP-OK-7F3A')
    expect(completedObjectiveIds(spec.objectives, history).has('http-get-observar')).toBe(true)
  })

  it('a home nao reflete o marcador do GET simples e nao conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain('HTTP-OK-7F3A')
    expect(completedObjectiveIds(spec.objectives, history).has('http-get-observar')).toBe(false)
  })

  it('o 301 leva de HTTP para HTTPS, o motor segue o redirect e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/inseguro' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.method).toBe('GET')
    expect(history[0]?.path).toBe('/inseguro')
    expect(history[0]?.response_body).toContain('CANAL-SEGURO-9D2E')
    expect(completedObjectiveIds(spec.objectives, history).has('http-para-https-redirect')).toBe(true)
  })

  it('a versao HTTPS traz o cabecalho HSTS e o marcador, concluindo o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/seguro' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_headers['Strict-Transport-Security']).toBe('max-age=31536000; includeSubDomains')
    expect(history[0]?.response_body).toContain('HSTS-ATIVO-4B8C')
    expect(completedObjectiveIds(spec.objectives, history).has('https-cabecalho-hsts')).toBe(true)
  })

  it('o canal HTTP sem TLS nao tem HSTS e nao conclui o objetivo do canal seguro', () => {
    const history = drive([
      { method: 'GET', path: '/sem-tls' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_headers['Strict-Transport-Security']).toBeUndefined()
    expect(history[0]?.response_body).not.toContain('HSTS-ATIVO-4B8C')
    expect(history[0]?.response_body).not.toContain('CANAL-SEGURO-9D2E')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('https-cabecalho-hsts')).toBe(false)
    expect(done.has('http-para-https-redirect')).toBe(false)
  })

  it('o caminho completo conclui os tres objetivos', () => {
    const history = drive([
      { method: 'GET', path: '/boas-vindas' },
      { method: 'GET', path: '/inseguro' },
      { method: 'GET', path: '/seguro' }
    ])
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('http-get-observar')).toBe(true)
    expect(done.has('http-para-https-redirect')).toBe(true)
    expect(done.has('https-cabecalho-hsts')).toBe(true)
  })
})
