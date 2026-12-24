import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import renderRaw from '../fixtures/render-ssti.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = renderRaw as unknown as WebLabSpec
const MATH = '{{7*7}}'
const CONFIG = '{{config.SECRET_KEY}}'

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

describe('render-ssti WebLab', () => {
  it('payload {{7*7}} e avaliado no servidor e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: `/saudacao?nome=${MATH}` }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Ola, 49')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('ssti-math-eval')).toBe(true)
    expect(done.has('ssti-config-leak')).toBe(false)
  })

  it('escalada {{config.SECRET_KEY}} vaza o segredo e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: `/saudacao?nome=${CONFIG}` }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('s3cr3t-jinja-config-2024')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('ssti-config-leak')).toBe(true)
    expect(done.has('ssti-math-eval')).toBe(false)
  })

  it('saudacao normal ecoa o nome escapado e nao conclui nenhum objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/saudacao?nome=Ana' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Ola, Ana')
    expect(history[0]?.response_body).not.toContain('Ola, 49')
    expect(history[0]?.response_body).not.toContain('s3cr3t-jinja-config-2024')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('o payload matematico cai no caminho benigno como texto literal, sem avaliar', () => {
    const history = drive([
      { method: 'GET', path: '/saudacao?nome=Bruno' }
    ])
    expect(history[0]?.response_body).toContain('Ola, Bruno')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
