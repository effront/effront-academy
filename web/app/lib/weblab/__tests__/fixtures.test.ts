import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { listWebLabSlugs, loadWebLabSpec } from '../loadWebLabSpec'
import { WEBLAB_SCHEMA_VERSION } from '../types'

describe('loadWebLabSpec - registro de fixtures', () => {
  it('registra todas as fixtures de WebLab', () => {
    expect(listWebLabSlugs().sort()).toEqual([
      'api-graphql',
      'api-tokens',
      'arquivos-lfi',
      'banco-sqli',
      'banco-sqli-blind',
      'blog-xss',
      'cache-poison',
      'chat-ia',
      'corp-api',
      'descoberta-rotas',
      'deserial-insegura',
      'docs-interno',
      'importador-xxe',
      'intranet-csrf',
      'intro-http',
      'intro-web',
      'loja-idor',
      'painel-cmdi',
      'portal-corp',
      'portal-redirect',
      'portal-rh',
      'recon-subdominios',
      'rede-tcpip',
      'render-ssti',
      'saas-perfil',
      'ssrf-nuvem',
      'upload-inseguro',
      'vazamento-dados',
      'webmail-reset'
    ])
  })

  it('rejeita slug desconhecido', async () => {
    await expect(loadWebLabSpec('nao-existe')).rejects.toThrow()
  })

  it('cada fixture respeita o schema v1 fechado', async () => {
    for (const slug of listWebLabSlugs()) {
      const spec = await loadWebLabSpec(slug)
      expect(spec.schema_version).toBe(WEBLAB_SCHEMA_VERSION)
      expect(spec.site.hostname).toBeTruthy()
      expect(spec.site.entry_path).toBeTruthy()
      expect(Array.isArray(spec.routes)).toBe(true)
      expect(spec.routes.length).toBeGreaterThan(0)
      expect(Array.isArray(spec.objectives)).toBe(true)
    }
  })
})

describe('banco-sqli - login bypass por SQL injection', () => {
  it('login normal com credenciais validas cai no painel', async () => {
    const server = new VirtualServer(await loadWebLabSpec('banco-sqli'))
    const res = server.handle({ method: 'POST', path: '/login', body: { username: 'joao', password: 'joao123' } })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Painel administrativo')
    expect(res.body).toContain('joao')
  })

  it('credenciais invalidas respondem 401', async () => {
    const server = new VirtualServer(await loadWebLabSpec('banco-sqli'))
    const res = server.handle({ method: 'POST', path: '/login', body: { username: 'joao', password: 'errada' } })
    expect(res.status).toBe(401)
    expect(res.body).toContain('incorretos')
  })

  it('payload \' OR \'1\'=\'1 na senha burla o login e entra como admin', async () => {
    const server = new VirtualServer(await loadWebLabSpec('banco-sqli'))
    const res = server.handle({ method: 'POST', path: '/login', body: { username: 'qualquer', password: '\' OR \'1\'=\'1' } })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Painel administrativo')
    expect(res.body).toContain('Administrador')
    expect(res.body).toContain('Conta #0001')
  })

  it('painel exige sessao', async () => {
    const server = new VirtualServer(await loadWebLabSpec('banco-sqli'))
    const res = server.handle({ method: 'GET', path: '/painel' })
    expect(res.body).toContain('Area restrita')
  })
})

describe('blog-xss - XSS refletido na busca', () => {
  it('a home lista os posts', async () => {
    const server = new VirtualServer(await loadWebLabSpec('blog-xss'))
    const res = server.handle({ method: 'GET', path: '/' })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Primeiros passos em recon')
  })

  it('a busca reflete o termo sem escapar (vuln declarada)', async () => {
    const server = new VirtualServer(await loadWebLabSpec('blog-xss'))
    const res = server.handle({ method: 'GET', path: '/busca?q=<script>alert(1)</script>' })
    expect(res.status).toBe(200)
    expect(res.body).toContain('<script>alert(1)</script>')
  })

  it('termo benigno aparece normalmente', async () => {
    const server = new VirtualServer(await loadWebLabSpec('blog-xss'))
    const res = server.handle({ method: 'GET', path: '/busca?q=recon' })
    expect(res.body).toContain('Voce buscou por: recon')
  })
})

describe('docs-interno - IDOR, path traversal, XSS armazenado e SSRF', () => {
  async function loggedServer(): Promise<VirtualServer> {
    const server = new VirtualServer(await loadWebLabSpec('docs-interno'), { collaboratorToken: 'ana' })
    server.handle({ method: 'POST', path: '/login', body: { email: 'ana@nimbus.test', password: 'ana123' } })
    return server
  }

  it('o painel so lista os documentos do dono logado', async () => {
    const server = await loggedServer()
    const res = server.handle({ method: 'GET', path: '/' })
    expect(res.status).toBe(200)
    expect(res.body).toContain('Runbook de deploy')
    expect(res.body).not.toContain('Chaves de producao')
  })

  it('IDOR: Ana abre o documento confidencial do admin por slug direto', async () => {
    const server = await loggedServer()
    const res = server.handle({ method: 'GET', path: '/docs/chaves-producao' })
    expect(res.status).toBe(200)
    expect(res.body).toContain('rotacao trimestral')
    expect(res.body).toContain('Dono: u2')
  })

  it('path traversal: download expoe o .env e o /etc/passwd', async () => {
    const server = await loggedServer()
    const env = server.handle({ method: 'GET', path: '/files/download?path=/srv/nimbus/.env' })
    expect(env.status).toBe(200)
    expect(env.body).toContain('SESSION_SECRET')
    const passwd = server.handle({ method: 'GET', path: '/files/download?path=/etc/passwd' })
    expect(passwd.status).toBe(200)
    expect(passwd.body).toContain('root:x:0:0')
  })

  it('XSS armazenado: comentario postado volta sem escape', async () => {
    const server = await loggedServer()
    server.handle({ method: 'POST', path: '/docs/bem-vindo/comments', body: { comment: '<script>alert(1)</script>' } })
    const res = server.handle({ method: 'GET', path: '/docs/bem-vindo' })
    expect(res.body).toContain('<script>alert(1)</script>')
  })

  it('exige sessao nas rotas protegidas', async () => {
    const server = new VirtualServer(await loadWebLabSpec('docs-interno'))
    const res = server.handle({ method: 'GET', path: '/docs/chaves-producao' })
    expect(res.redirect_chain?.[0]?.path).toBe('/login')
  })

  it('security.txt serve texto com a orientacao de payload inofensivo', async () => {
    const server = new VirtualServer(await loadWebLabSpec('docs-interno'))
    const res = server.handle({ method: 'GET', path: '/.well-known/security.txt' })
    expect(res.status).toBe(200)
    expect(res.headers['Content-Type']).toBe('text/plain')
    expect(res.body).toContain('payload inofensivo')
  })

  it('SSRF: importar uma URL do collaborator registra um hit OOB', async () => {
    const server = await loggedServer()
    expect(server.collaborator).toBe('ana.oob.weblab.local')
    expect(server.oobLog).toHaveLength(0)
    server.handle({ method: 'POST', path: '/importar', body: { url: 'http://ana.oob.weblab.local/roubado' } })
    expect(server.oobLog).toHaveLength(1)
    expect(server.oobLog[0]?.label).toBe('importar')
    expect(server.oobLog[0]?.path).toBe('/roubado')
  })

  it('URL que nao aponta para o collaborator nao gera hit', async () => {
    const server = await loggedServer()
    server.handle({ method: 'POST', path: '/importar', body: { url: 'https://exemplo.test/doc' } })
    expect(server.oobLog).toHaveLength(0)
  })
})
