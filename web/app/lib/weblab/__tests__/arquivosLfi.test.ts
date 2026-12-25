import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import lfiRaw from '../fixtures/arquivos-lfi.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = lfiRaw as unknown as WebLabSpec
const PASSWD = '/arquivo?nome=../../../../etc/passwd'
const CONFIG = '/arquivo?nome=../../../../var/www/portal/config.php'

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

describe('arquivos-lfi WebLab', () => {
  it('path traversal vaza o /etc/passwd e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: PASSWD }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('root:x:0:0')
    expect(completedObjectiveIds(spec.objectives, history).has('lfi-etc-passwd')).toBe(true)
  })

  it('path traversal vaza o config.php com credenciais e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: CONFIG }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('S3nh4-Sup3r-S3cr3t4-2024')
    expect(completedObjectiveIds(spec.objectives, history).has('lfi-config-segredo')).toBe(true)
  })

  it('leitura normal entrega o documento legitimo e nao vaza nenhum marcador', () => {
    const history = drive([
      { method: 'GET', path: '/arquivo?nome=relatorio.pdf' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Relatorio trimestral 2024')
    expect(history[0]?.response_body).not.toContain('root:x:0:0')
    expect(history[0]?.response_body).not.toContain('S3nh4-Sup3r-S3cr3t4-2024')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('arquivo inexistente retorna 404 e nao conclui objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/arquivo?nome=naoexiste.pdf' }
    ])
    expect(history[0]?.status).toBe(404)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('a home lista os documentos sem revelar os arquivos do sistema', () => {
    const history = drive([
      { method: 'GET', path: '/' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('relatorio.pdf')
    expect(history[0]?.response_body).not.toContain('root:x:0:0')
    expect(history[0]?.response_body).not.toContain('S3nh4-Sup3r-S3cr3t4-2024')
  })
})
