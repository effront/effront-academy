import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import reconRaw from '../fixtures/recon-web.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = reconRaw as unknown as WebLabSpec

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

describe('recon-web WebLab', () => {
  it('o robots.txt revela a area interna e visita-la conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/robots.txt' },
      { method: 'GET', path: '/painel-interno' }
    ])
    expect(history[0]?.response_body).toContain('Disallow: /painel-interno')
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('PAINEL_INTERNO_EXPOSTO')
    expect(completedObjectiveIds(spec.objectives, history).has('recon-robots-painel')).toBe(true)
  })

  it('o comentario no HTML cita o backup e baixa-lo conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/backup-2024.sql' }
    ])
    expect(history[0]?.response_body).toContain('/backup-2024.sql')
    expect(history[1]?.response_body).toContain('DUMP_SQL_VAZADO')
    expect(completedObjectiveIds(spec.objectives, history).has('recon-comment-backup')).toBe(true)
  })

  it('o sitemap.xml entrega a rota nao linkada e acessa-la conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/sitemap.xml' },
      { method: 'GET', path: '/relatorios-internos' }
    ])
    expect(history[0]?.response_body).toContain('/relatorios-internos')
    expect(history[1]?.response_body).toContain('RELATORIO_INTERNO_VAZADO')
    expect(completedObjectiveIds(spec.objectives, history).has('recon-sitemap-relatorio')).toBe(true)
  })

  it('so navegar pelas paginas publicas e pelas fontes nao conclui nenhum objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/produtos' },
      { method: 'GET', path: '/robots.txt' },
      { method: 'GET', path: '/sitemap.xml' }
    ])
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
