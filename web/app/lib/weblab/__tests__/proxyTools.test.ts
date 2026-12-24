import { describe, expect, it } from 'vitest'
import { diffLines, diffSummary } from '../diff'
import { draftFromEntry, draftFromRequest, draftToRequest, formatBody, formatRawResponse, parseBody, splitMethodPath } from '../proxyKit'
import type { TranscriptEntry } from '../types'

describe('diffLines', () => {
  it('marca linhas iguais', () => {
    const lines = diffLines('a\nb', 'a\nb')
    expect(lines.every(l => l.kind === 'same')).toBe(true)
    expect(diffSummary(lines)).toEqual({ added: 0, removed: 0, same: 2 })
  })

  it('detecta adicao e remocao', () => {
    const lines = diffLines('a\nb\nc', 'a\nx\nc')
    const summary = diffSummary(lines)
    expect(summary.added).toBe(1)
    expect(summary.removed).toBe(1)
    expect(summary.same).toBe(2)
  })

  it('lida com um lado vazio', () => {
    const summary = diffSummary(diffLines('', 'nova'))
    expect(summary.added).toBe(1)
  })
})

describe('proxyKit body', () => {
  it('formata e reparsa preservando os campos', () => {
    const body = { email: 'ana@loja.test', password: 'ana123' }
    const text = formatBody(body)
    expect(text).toBe('email=ana@loja.test\npassword=ana123')
    expect(parseBody(text)).toEqual(body)
  })

  it('parse de texto vazio e undefined', () => {
    expect(parseBody('   ')).toBeUndefined()
    expect(formatBody(undefined)).toBe('')
  })

  it('preserva o payload de injection com = no valor', () => {
    const parsed = parseBody('username=admin\npassword=\' OR \'1\'=\'1')
    expect(parsed).toEqual({ username: 'admin', password: '\' OR \'1\'=\'1' })
  })
})

describe('proxyKit draft', () => {
  const entry: TranscriptEntry = {
    id: 'req-3',
    method: 'POST',
    path: '/login',
    status: 302,
    request_body: { email: 'ana@loja.test', password: 'ana123' },
    response_headers: { Location: '/orders' },
    response_body: '',
    timestamp: 0
  }

  it('cria draft a partir de entrada do historico', () => {
    expect(draftFromEntry(entry)).toEqual({
      method: 'POST',
      path: '/login',
      bodyText: 'email=ana@loja.test\npassword=ana123'
    })
  })

  it('draft em branco quando nao ha semente', () => {
    expect(draftFromEntry(null)).toEqual({ method: 'GET', path: '/', bodyText: '' })
    expect(draftFromRequest(null)).toEqual({ method: 'GET', path: '/', bodyText: '' })
  })

  it('converte draft em requisicao normalizada', () => {
    expect(draftToRequest({ method: 'get', path: ' /x ', bodyText: '' })).toEqual({ method: 'GET', path: '/x' })
    expect(draftToRequest({ method: 'POST', path: '/login', bodyText: 'a=1' })).toEqual({
      method: 'POST',
      path: '/login',
      body: { a: '1' }
    })
  })

  it('tolera a request line colada no campo de path', () => {
    expect(splitMethodPath('GET', 'GET /docs/chaves-producao')).toEqual({
      method: 'GET',
      path: '/docs/chaves-producao'
    })
    expect(splitMethodPath('GET', 'POST /login HTTP/1.1')).toEqual({ method: 'POST', path: '/login' })
    expect(splitMethodPath('get', ' docs/x ')).toEqual({ method: 'GET', path: '/docs/x' })
    expect(splitMethodPath('GET', '/docs/ok')).toEqual({ method: 'GET', path: '/docs/ok' })
  })
})

describe('formatRawResponse', () => {
  it('monta um raw HTTP legivel', () => {
    const raw = formatRawResponse(200, { 'Content-Type': 'text/html' }, '<h1>oi</h1>')
    expect(raw).toBe('HTTP 200\nContent-Type: text/html\n\n<h1>oi</h1>')
  })
})
