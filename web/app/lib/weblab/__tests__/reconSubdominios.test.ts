import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import reconRaw from '../fixtures/recon-subdominios.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = reconRaw as unknown as WebLabSpec
const SEGREDO = 'sk_test_EFFR0NT_staging_9f2c7a41'
const SUBDOMINIO_ESQUECIDO = 'dev.empresa.weblab.test'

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

describe('recon-subdominios WebLab', () => {
  it('a consulta ao CT log revela o subdominio esquecido e conclui o discovery', () => {
    const history = drive([
      { method: 'GET', path: '/ct?q=empresa.weblab.test' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain(SUBDOMINIO_ESQUECIDO)
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('recon-ct-subdominio-esquecido')).toBe(true)
    // Consultar o CT nao da acesso ao segredo do staging.
    expect(history[0]?.response_body).not.toContain(SEGREDO)
    expect(done.has('recon-staging-segredo')).toBe(false)
  })

  it('acessar o vhost de homologacao vaza o segredo e conclui o objetivo de request', () => {
    const history = drive([
      { method: 'GET', path: '/ct?q=empresa.weblab.test' },
      { method: 'GET', path: '/vhost/dev' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain(SEGREDO)
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('recon-staging-segredo')).toBe(true)
    // O vhost nao reimprime o hostname do CT, mantendo os marcadores exclusivos.
    expect(history[1]?.response_body).not.toContain(SUBDOMINIO_ESQUECIDO)
  })

  it('o fluxo completo (home -> CT -> vhost) conclui os dois objetivos', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/ct?q=empresa.weblab.test' },
      { method: 'GET', path: '/vhost/dev' }
    ])
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('recon-ct-subdominio-esquecido')).toBe(true)
    expect(done.has('recon-staging-segredo')).toBe(true)
    expect(done.size).toBe(2)
  })

  it('o estado benigno (home + vhost www) nao conclui nenhum objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/' },
      { method: 'GET', path: '/vhost/www' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain(SUBDOMINIO_ESQUECIDO)
    expect(history[0]?.response_body).not.toContain(SEGREDO)
    expect(history[1]?.response_body).not.toContain(SEGREDO)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
