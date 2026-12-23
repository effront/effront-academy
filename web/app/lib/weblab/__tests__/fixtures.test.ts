import { describe, expect, it } from 'vitest'
import { VirtualServer } from '../engine'
import { listWebLabSlugs, loadWebLabSpec } from '../loadWebLabSpec'
import { WEBLAB_SCHEMA_VERSION } from '../types'

describe('loadWebLabSpec - registro de fixtures', () => {
  it('registra loja-idor, banco-sqli e blog-xss', () => {
    expect(listWebLabSlugs().sort()).toEqual(['banco-sqli', 'blog-xss', 'loja-idor'])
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
