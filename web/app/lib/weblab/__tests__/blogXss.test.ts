import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import blogRaw from '../fixtures/blog-xss.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = blogRaw as unknown as WebLabSpec
const PAYLOAD = '<script>alert(document.cookie)</script>'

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

describe('blog-xss WebLab', () => {
  it('XSS refletido na busca conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: `/busca?q=${PAYLOAD}` }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('buscou por: <script')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('xss-reflected-search')).toBe(true)
    expect(done.has('xss-stored-comment')).toBe(false)
  })

  it('XSS armazenado no comentario conclui o objetivo apos o redirect', () => {
    const history = drive([
      { method: 'POST', path: '/comentar', body: { post_id: 'p1', autor: 'visitante', texto: PAYLOAD } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('</b> <script')
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('xss-stored-comment')).toBe(true)
    expect(done.has('xss-reflected-search')).toBe(false)
  })

  it('abrir um post com comentario benigno nao conclui nada', () => {
    const history = drive([
      { method: 'GET', path: '/post/p1' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Otimo post')
    expect(history[0]?.response_body).not.toContain('</b> <script')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
