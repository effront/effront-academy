import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import portalRaw from '../fixtures/portal-corp.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = portalRaw as unknown as WebLabSpec
const NOSQL = '{"$ne":null}'
const LDAP = '*)(uid=*))(|(uid=*'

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

describe('portal-corp WebLab', () => {
  it('bypass de login por injecao NoSQL segue o redirect e vaza a flag do admin', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'admin', password: NOSQL } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('FLAG-NOSQL-BYPASS-7731')
    expect(completedObjectiveIds(spec.objectives, history).has('nosql-auth-bypass')).toBe(true)
  })

  it('injecao LDAP com curinga lista o diretorio inteiro e vaza a nota sensivel', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'carlos', password: 'carlos123' } },
      { method: 'GET', path: `/diretorio?filtro=${LDAP}` }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('senha-ldap-rootDN-9914')
    expect(completedObjectiveIds(spec.objectives, history).has('ldap-wildcard-dump')).toBe(true)
  })

  it('login valido de colaborador autentica sem revelar a flag do admin', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'carlos', password: 'carlos123' } }
    ])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Painel corporativo')
    expect(history[0]?.response_body).not.toContain('FLAG-NOSQL-BYPASS-7731')
    expect(completedObjectiveIds(spec.objectives, history).has('nosql-auth-bypass')).toBe(false)
  })

  it('busca normal no diretorio nao expoe a nota sensivel', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'carlos', password: 'carlos123' } },
      { method: 'GET', path: '/diretorio?filtro=admin' }
    ])
    expect(history[1]?.status).toBe(200)
    expect(history[1]?.response_body).toContain('Conta de Servico')
    expect(history[1]?.response_body).not.toContain('senha-ldap-rootDN-9914')
    expect(completedObjectiveIds(spec.objectives, history).has('ldap-wildcard-dump')).toBe(false)
  })

  it('credenciais invalidas sao rejeitadas e nenhum objetivo conclui', () => {
    const history = drive([
      { method: 'POST', path: '/login', body: { username: 'carlos', password: 'errado' } }
    ])
    expect(history[0]?.status).toBe(401)
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
