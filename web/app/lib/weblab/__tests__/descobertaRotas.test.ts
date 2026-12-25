import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import descobertaRaw from '../fixtures/descoberta-rotas.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = descobertaRaw as unknown as WebLabSpec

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

describe('descoberta-rotas WebLab', () => {
  it('descobre o painel interno fora do menu e conclui o objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/admin' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Painel interno')
    expect(completedObjectiveIds(spec.objectives, history).has('enum-admin-oculto')).toBe(true)
  })

  it('descobre o backup exposto e vaza a credencial', () => {
    const history = drive([
      { method: 'GET', path: '/backup' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Vazou-no-backup!')
    expect(completedObjectiveIds(spec.objectives, history).has('enum-backup-exposto')).toBe(true)
  })

  it('descobre o .git/config exposto e revela o remote interno', () => {
    const history = drive([
      { method: 'GET', path: '/.git/config' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('infra/corp.git')
    expect(completedObjectiveIds(spec.objectives, history).has('enum-git-config')).toBe(true)
  })

  it('a pagina inicial nao contem nenhum marcador e nao conclui objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/' }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain('Painel interno')
    expect(history[0]?.response_body).not.toContain('Vazou-no-backup!')
    expect(history[0]?.response_body).not.toContain('infra/corp.git')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('rotas inexistentes respondem 404 e nao concluem objetivo', () => {
    const history = drive([
      { method: 'GET', path: '/nao-existe' },
      { method: 'GET', path: '/qualquer-coisa' }
    ])
    expect(history[0]?.status).toBe(404)
    expect(history[1]?.status).toBe(404)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('a varredura da wordlist padrao conclui os tres objetivos de descoberta', () => {
    const paths = ['admin', 'login', 'backup', 'config', '.git', '.git/config', 'status']
    const history = drive(paths.map(word => ({ method: 'GET', path: `/${word}` })))
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('enum-admin-oculto')).toBe(true)
    expect(done.has('enum-backup-exposto')).toBe(true)
    expect(done.has('enum-git-config')).toBe(true)
    expect(done.size).toBe(3)
  })
})
