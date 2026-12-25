import { describe, expect, it } from 'vitest'
import { completedObjectiveIds, objectiveMet } from '../objectives'
import type { TranscriptEntry, WebLabObjective } from '../types'

function entry(partial: Partial<TranscriptEntry>): TranscriptEntry {
  return {
    id: 'req-1',
    method: 'GET',
    path: '/',
    status: 200,
    request_body: undefined,
    response_headers: {},
    response_body: '',
    timestamp: 0,
    ...partial
  }
}

const idor: WebLabObjective = {
  id: 'docs-idor-confidencial',
  kind: 'request',
  title: 'IDOR',
  assert: { method: 'GET', path: '/docs/chaves-producao', status: 200, body_includes: 'rotacao trimestral' }
}

describe('objectiveMet', () => {
  it('marca concluido quando uma requisicao bate com todo o assert', () => {
    const history = [
      entry({ method: 'GET', path: '/docs/runbook-deploy', status: 200, response_body: 'Runbook' }),
      entry({ method: 'GET', path: '/docs/chaves-producao', status: 200, response_body: 'Politica de rotacao trimestral das chaves.' })
    ]
    expect(objectiveMet(idor, history)).toBe(true)
  })

  it('nao marca quando o path confere mas o corpo esperado nao aparece', () => {
    const history = [entry({ path: '/docs/chaves-producao', status: 200, response_body: 'acesso negado' })]
    expect(objectiveMet(idor, history)).toBe(false)
  })

  it('nao marca quando o metodo diverge', () => {
    const history = [entry({ method: 'POST', path: '/docs/chaves-producao', status: 200, response_body: 'rotacao trimestral' })]
    expect(objectiveMet(idor, history)).toBe(false)
  })

  it('ignora o status quando o assert nao declara', () => {
    const obj: WebLabObjective = { id: 'x', kind: 'request', title: 'x', assert: { path: '/a' } }
    expect(objectiveMet(obj, [entry({ path: '/a', status: 404 })])).toBe(true)
  })
})

describe('completedObjectiveIds', () => {
  it('retorna apenas os ids satisfeitos', () => {
    const objs: WebLabObjective[] = [
      idor,
      { id: 'outro', kind: 'request', title: 'outro', assert: { path: '/nunca' } }
    ]
    const history = [entry({ path: '/docs/chaves-producao', status: 200, response_body: 'rotacao trimestral' })]
    const done = completedObjectiveIds(objs, history)
    expect(done.has('docs-idor-confidencial')).toBe(true)
    expect(done.has('outro')).toBe(false)
    expect(done.size).toBe(1)
  })
})
