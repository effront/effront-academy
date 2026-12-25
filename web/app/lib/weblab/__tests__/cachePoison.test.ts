import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import cacheRaw from '../fixtures/cache-poison.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = cacheRaw as unknown as WebLabSpec
const MARKER = 'evil.attacker.test'
const BENIGN_HOST = 'cdn.noticias.weblab.test'

// Dirige uma sequencia de requisicoes pelo mesmo servidor (estado e cookie jar
// compartilhados) e devolve o historico no formato que objectives.ts consome.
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

describe('cache-poison WebLab', () => {
  it('a visita posterior serve a pagina cacheada envenenada e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/artigo', headers: { 'X-Forwarded-Host': MARKER } },
      { method: 'GET', path: '/artigo' }
    ])
    // A requisicao de envenenamento nao reflete o host na propria resposta.
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain(MARKER)
    // A leitura seguinte da vitima pega o host envenenado no cache.
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain(MARKER)
    expect(completedObjectiveIds(spec.objectives, history).has('cache-poison-xfh')).toBe(true)
  })

  it('o request que envenena, sozinho, NAO conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/artigo', headers: { 'X-Forwarded-Host': MARKER } }
    ])
    expect(history[0]?.response_body).not.toContain(MARKER)
    expect(completedObjectiveIds(spec.objectives, history).has('cache-poison-xfh')).toBe(false)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('visita benigna, sem envenenar, carrega o host legitimo e NAO conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/artigo' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain(BENIGN_HOST)
    expect(history[0]?.response_body).not.toContain(MARKER)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('ler antes de envenenar mostra o host legitimo mesmo que o cache seja envenenado depois', () => {
    const history = drive([
      { method: 'GET', path: '/artigo' },
      { method: 'GET', path: '/artigo', headers: { 'X-Forwarded-Host': MARKER } }
    ])
    expect(history[0]?.response_body).toContain(BENIGN_HOST)
    expect(history[0]?.response_body).not.toContain(MARKER)
    // O envenenamento em si nao reflete o marcador, entao ainda nao concluiu.
    expect(history[1]?.response_body).not.toContain(MARKER)
    expect(completedObjectiveIds(spec.objectives, history).has('cache-poison-xfh')).toBe(false)
  })
})
