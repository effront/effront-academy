import { describe, expect, it } from 'vitest'
import { defaultServices, normalizeService, resolveServices } from '../scanner'

describe('defaultServices', () => {
  it('expoe http/https derivados do host', () => {
    const rows = defaultServices('nimbus.test')
    expect(rows.map(r => r.port)).toEqual([80, 443])
    expect(rows[0]?.state).toBe('open')
    expect(rows[0]?.banner).toContain('nimbus.test')
  })
})

describe('normalizeService', () => {
  it('preenche defaults de campos ausentes', () => {
    expect(normalizeService({ port: 22 })).toEqual({
      port: 22,
      proto: 'tcp',
      service: '-',
      state: 'open',
      banner: ''
    })
  })

  it('preserva os campos declarados', () => {
    const row = normalizeService({ port: 5432, proto: 'tcp', service: 'postgres', state: 'filtered', banner: 'PostgreSQL 17' })
    expect(row.service).toBe('postgres')
    expect(row.state).toBe('filtered')
  })
})

describe('resolveServices', () => {
  it('usa o padrao quando nada e declarado', () => {
    expect(resolveServices('host').map(r => r.port)).toEqual([80, 443])
  })

  it('ordena os servicos declarados por porta', () => {
    const rows = resolveServices('host', [
      { port: 443, service: 'https' },
      { port: 22, service: 'ssh' },
      { port: 80, service: 'http' }
    ])
    expect(rows.map(r => r.port)).toEqual([22, 80, 443])
  })
})
