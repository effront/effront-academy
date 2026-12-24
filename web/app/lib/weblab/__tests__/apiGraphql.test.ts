import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import apiGraphqlRaw from '../fixtures/api-graphql.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = apiGraphqlRaw as unknown as WebLabSpec

// Payloads canonicos: o router casa match.body por igualdade EXATA de string,
// entao cada query GraphQL abaixo precisa ser enviada verbatim para casar a rota
// vulneravel correspondente. Mesmo texto usado no fixture e na descricao do
// objetivo.
const INTROSPECTION = '{__schema{types{name fields{name}}}}'
const FIELD_SUGGEST = '{ usr { id } }'
const BOLA = '{ user(id:"u2"){ email role token } }'
const BENIGN = '{ user(id:"u1"){ email } }'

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

describe('api-graphql WebLab', () => {
  it('introspection devolve o schema com o campo token e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/graphql', body: { query: INTROSPECTION } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('"name":"token"')
    expect(completedObjectiveIds(spec.objectives, history).has('gql-introspection')).toBe(true)
  })

  it('campo errado vaza o nome correto pela sugestao de erro e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/graphql', body: { query: FIELD_SUGGEST } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Did you mean')
    expect(completedObjectiveIds(spec.objectives, history).has('gql-field-suggestion')).toBe(true)
  })

  it('IDOR por resolver (BOLA) expoe o token do admin e conclui o objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/graphql', body: { query: BOLA } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('tok-admin-SECRETO')
    expect(history[0]?.response_body).toContain('admin@loja.test')
    expect(completedObjectiveIds(spec.objectives, history).has('gql-idor-campo')).toBe(true)
  })

  it('consulta benigna do proprio perfil nao dispara nenhum objetivo', () => {
    const history = drive([
      { method: 'POST', path: '/graphql', body: { query: BENIGN } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).not.toContain('"name":"token"')
    expect(history[0]?.response_body).not.toContain('Did you mean')
    expect(history[0]?.response_body).not.toContain('tok-admin-SECRETO')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
