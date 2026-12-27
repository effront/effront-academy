import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { completedObjectiveIds } from '../objectives'
import blindRaw from '../fixtures/banco-sqli-blind.json'
import type { TranscriptEntry, VirtualRequest, WebLabSpec } from '../types'

const spec = blindRaw as unknown as WebLabSpec

// Payloads canonicos do lab de SQLi cego.
const BOOL_TRUE = '1\' AND \'1\'=\'1'
const BOOL_FALSE = '1\' AND \'1\'=\'2'
const EXTRACT = '\' AND SUBSTRING((SELECT senha FROM usuarios LIMIT 1),1,1)=\'C\'-- -'
const TIME = '\' OR SLEEP(5)-- -'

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

describe('banco-sqli-blind WebLab', () => {
  it('a pagina de rastreio carrega o formulario de consulta', () => {
    const history = drive([{ method: 'GET', path: '/rastreio' }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Consulte a situacao de um pedido')
  })

  it('SQLi cego booleano: condicao verdadeira devolve o estado positivo e conclui o objetivo', () => {
    const history = drive([{ method: 'GET', path: `/consulta?pedido=${BOOL_TRUE}` }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('diferenca-booleana-confirmada')
    expect(completedObjectiveIds(spec.objectives, history).has('sqli-blind-boolean')).toBe(true)
  })

  it('SQLi cego booleano: condicao falsa devolve o estado negativo e NAO conclui o objetivo', () => {
    const history = drive([{ method: 'GET', path: `/consulta?pedido=${BOOL_FALSE}` }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('condicao-booleana-falsa')
    expect(history[0]?.response_body).not.toContain('diferenca-booleana-confirmada')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('extracao caractere a caractere confirma o primeiro caractere e conclui o objetivo', () => {
    const history = drive([{ method: 'GET', path: `/consulta?pedido=${EXTRACT}` }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('caractere-confirmado: C')
    expect(completedObjectiveIds(spec.objectives, history).has('sqli-blind-extract')).toBe(true)
  })

  it('time-based: o SLEEP sinaliza o atraso no corpo e conclui o objetivo', () => {
    const history = drive([{ method: 'GET', path: `/consulta?pedido=${TIME}` }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('resposta-atrasada-5000-ms')
    expect(completedObjectiveIds(spec.objectives, history).has('sqli-blind-time')).toBe(true)
  })

  it('os tres payloads vulneraveis juntos concluem os tres objetivos', () => {
    const history = drive([
      { method: 'GET', path: `/consulta?pedido=${BOOL_TRUE}` },
      { method: 'GET', path: `/consulta?pedido=${EXTRACT}` },
      { method: 'GET', path: `/consulta?pedido=${TIME}` }
    ])
    const done = completedObjectiveIds(spec.objectives, history)
    expect(done.has('sqli-blind-boolean')).toBe(true)
    expect(done.has('sqli-blind-extract')).toBe(true)
    expect(done.has('sqli-blind-time')).toBe(true)
    expect(done.size).toBe(3)
  })

  it('consulta benigna de pedido valido mostra o estado positivo sem marcadores', () => {
    const history = drive([{ method: 'GET', path: '/consulta?pedido=1001' }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Pedido encontrado')
    expect(history[0]?.response_body).toContain('Em transporte')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })

  it('consulta benigna de pedido inexistente mostra o estado negativo sem marcadores', () => {
    const history = drive([{ method: 'GET', path: '/consulta?pedido=9999' }])
    expect(history[0]?.status).toBe(200)
    expect(history[0]?.response_body).toContain('Nenhum pedido encontrado')
    expect(completedObjectiveIds(spec.objectives, history).size).toBe(0)
  })
})
