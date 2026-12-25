import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import type { HandlerOp, VirtualResponse, WebLabRoute, WebLabSpec } from '../types'
import lojaRaw from '../fixtures/loja-idor.json'

const loja = lojaRaw as unknown as WebLabSpec

function specWith(routes: WebLabRoute[], templates: Record<string, string> = {}): WebLabSpec {
  return {
    schema_version: 1,
    site: {
      hostname: 'test.local',
      title: 'Test',
      entry_path: '/',
      initial_state: { tables: {}, sessions: {} }
    },
    routes,
    templates,
    objectives: []
  }
}

function respondBody(body: string, status = 200): HandlerOp[] {
  return [{ op: 'respond', status, body }]
}

describe('router', () => {
  it('casa por metodo e devolve 404 para metodo errado', () => {
    const server = new VirtualServer(specWith([
      { method: 'GET', path: '/a', handler: respondBody('a') }
    ]))
    expect(server.handle({ method: 'GET', path: '/a' }).body).toBe('a')
    expect(server.handle({ method: 'POST', path: '/a' }).status).toBe(404)
  })

  it('captura :param no path', () => {
    const server = new VirtualServer(specWith([
      { method: 'GET', path: '/u/:id', handler: respondBody('id={{params.id}}') }
    ]))
    expect(server.handle({ method: 'GET', path: '/u/42' }).body).toBe('id=42')
  })

  it('aplica matcher de query com primeiro-match', () => {
    const server = new VirtualServer(specWith([
      { method: 'GET', path: '/s', match: { query: { q: 'x' } }, handler: respondBody('match-x') },
      { method: 'GET', path: '/s', handler: respondBody('default') }
    ]))
    expect(server.handle({ method: 'GET', path: '/s?q=x' }).body).toBe('match-x')
    expect(server.handle({ method: 'GET', path: '/s?q=y' }).body).toBe('default')
  })

  it('aplica matcher de body', () => {
    const server = new VirtualServer(specWith([
      { method: 'POST', path: '/f', match: { body: { action: 'delete' } }, handler: respondBody('DEL') },
      { method: 'POST', path: '/f', handler: respondBody('OTHER') }
    ]))
    expect(server.handle({ method: 'POST', path: '/f', body: { action: 'delete' } }).body).toBe('DEL')
    expect(server.handle({ method: 'POST', path: '/f', body: { action: 'read' } }).body).toBe('OTHER')
  })

  it('devolve 404 para rota inexistente', () => {
    const server = new VirtualServer(specWith([
      { method: 'GET', path: '/a', handler: respondBody('a') }
    ]))
    expect(server.handle({ method: 'GET', path: '/nope' }).status).toBe(404)
  })

  it('escapa valores interpolados no corpo', () => {
    const server = new VirtualServer(specWith([
      { method: 'GET', path: '/x/:v', handler: respondBody('<b>{{params.v}}</b>') }
    ]))
    const res = server.handle({ method: 'GET', path: '/x/%3Cscript%3E' })
    expect(res.body).toBe('<b>&lt;script&gt;</b>')
  })
})

describe('cookies e sessao (loja-idor)', () => {
  it('nega /orders sem cookie e redireciona ao login', () => {
    const server = new VirtualServer(loja)
    const res = server.handle({ method: 'GET', path: '/orders' })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Entre para ver seus pedidos')
    expect(res.redirect_chain?.[0]?.path).toBe('/login')
  })

  it('login com credenciais validas emite cookie e mostra so os pedidos do dono', () => {
    const server = new VirtualServer(loja)
    const res = server.handle({ method: 'POST', path: '/login', body: { email: 'ana@loja.test', password: 'ana123' } })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Notebook Pro 14')
    expect(res.body).toContain('Mouse sem fio')
    expect(res.body).not.toContain('Teclado mecanico')
  })

  it('login com credenciais invalidas responde 401', () => {
    const server = new VirtualServer(loja)
    const res = server.handle({ method: 'POST', path: '/login', body: { email: 'ana@loja.test', password: 'errada' } })
    expect(res.status).toBe(401)
    expect(res.body).toContain('incorretos')
  })

  it('logout destroi a sessao', () => {
    const server = new VirtualServer(loja)
    server.handle({ method: 'POST', path: '/login', body: { email: 'ana@loja.test', password: 'ana123' } })
    server.handle({ method: 'GET', path: '/logout' })
    const res = server.handle({ method: 'GET', path: '/orders' })
    expect(res.body).toContain('Entre para ver seus pedidos')
  })

  it('IDOR: usuario logado acessa pedido de outro dono', () => {
    const server = new VirtualServer(loja)
    server.handle({ method: 'POST', path: '/login', body: { email: 'bruno@loja.test', password: 'bruno123' } })
    const res = server.handle({ method: 'GET', path: '/orders/1001' })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Notebook Pro 14')
    expect(res.body).toContain('Dono do pedido: u1')
    expect(res.body).toContain('Visualizando como: bruno@loja.test')
  })

  it('pedido inexistente responde 404', () => {
    const server = new VirtualServer(loja)
    server.handle({ method: 'POST', path: '/login', body: { email: 'ana@loja.test', password: 'ana123' } })
    const res = server.handle({ method: 'GET', path: '/orders/9999' })
    expect(res.status).toBe(404)
  })
})

describe('oob_emit - collaborator', () => {
  function oobSpec(): WebLabSpec {
    return specWith([
      {
        method: 'POST',
        path: '/fetch',
        handler: [
          { op: 'oob_emit', target: '{{body.url}}', label: 'webhook' },
          { op: 'respond', status: 200, body: 'ok' }
        ]
      }
    ])
  }

  it('deriva o dominio do token injetado', () => {
    const server = new VirtualServer(oobSpec(), { collaboratorToken: 'abc' })
    expect(server.collaborator).toBe('abc.oob.weblab.local')
  })

  it('registra hit quando o alvo aponta para o dominio', () => {
    const server = new VirtualServer(oobSpec(), { collaboratorToken: 'abc' })
    server.handle({ method: 'POST', path: '/fetch', body: { url: 'http://abc.oob.weblab.local/x?y=1' } })
    expect(server.oobLog).toHaveLength(1)
    expect(server.oobLog[0]).toMatchObject({ seq: 1, label: 'webhook', host: 'abc.oob.weblab.local', path: '/x?y=1' })
  })

  it('aceita subdominio do collaborator', () => {
    const server = new VirtualServer(oobSpec(), { collaboratorToken: 'abc' })
    server.handle({ method: 'POST', path: '/fetch', body: { url: 'sub.abc.oob.weblab.local' } })
    expect(server.oobLog).toHaveLength(1)
    expect(server.oobLog[0]?.path).toBe('/')
  })

  it('ignora alvos de outros dominios', () => {
    const server = new VirtualServer(oobSpec(), { collaboratorToken: 'abc' })
    server.handle({ method: 'POST', path: '/fetch', body: { url: 'http://evil.test/x' } })
    expect(server.oobLog).toHaveLength(0)
  })

  it('reset limpa os hits e reinicia a numeracao', () => {
    const server = new VirtualServer(oobSpec(), { collaboratorToken: 'abc' })
    server.handle({ method: 'POST', path: '/fetch', body: { url: 'http://abc.oob.weblab.local/a' } })
    server.reset()
    expect(server.oobLog).toHaveLength(0)
    server.handle({ method: 'POST', path: '/fetch', body: { url: 'http://abc.oob.weblab.local/b' } })
    expect(server.oobLog[0]?.seq).toBe(1)
  })
})

describe('replay determinístico', () => {
  function run(server: VirtualServer): VirtualResponse {
    server.handle({ method: 'POST', path: '/login', body: { email: 'bruno@loja.test', password: 'bruno123' } })
    return server.handle({ method: 'GET', path: '/orders/1001' })
  }

  it('mesma sequencia produz o mesmo resultado', () => {
    const a = run(new VirtualServer(loja))
    const b = run(new VirtualServer(loja))
    expect(a.status).toBe(b.status)
    expect(a.body).toBe(b.body)
  })

  it('reset volta o servidor ao estado inicial', () => {
    const server = new VirtualServer(loja)
    server.handle({ method: 'POST', path: '/login', body: { email: 'ana@loja.test', password: 'ana123' } })
    server.reset()
    const res = server.handle({ method: 'GET', path: '/orders' })
    expect(res.body).toContain('Entre para ver seus pedidos')
  })
})
