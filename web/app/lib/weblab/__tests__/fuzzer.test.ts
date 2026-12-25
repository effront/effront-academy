import { describe, expect, it } from 'vitest'
import { classifyStatus, fuzzPath, parseWordlist } from '../fuzzer'

describe('classifyStatus', () => {
  it('classifica cada faixa de status', () => {
    expect(classifyStatus(200)).toBe('found')
    expect(classifyStatus(204)).toBe('found')
    expect(classifyStatus(302)).toBe('redirect')
    expect(classifyStatus(401)).toBe('forbidden')
    expect(classifyStatus(403)).toBe('forbidden')
    expect(classifyStatus(404)).toBe('miss')
    expect(classifyStatus(500)).toBe('error')
  })
})

describe('fuzzPath', () => {
  it('junta prefixo e palavra sem barra dupla e sempre com / inicial', () => {
    expect(fuzzPath('/', 'admin')).toBe('/admin')
    expect(fuzzPath('/api', 'users')).toBe('/api/users')
    expect(fuzzPath('/api/', 'users')).toBe('/api/users')
    expect(fuzzPath('/', '/admin')).toBe('/admin')
    expect(fuzzPath('', 'docs')).toBe('/docs')
  })
})

describe('parseWordlist', () => {
  it('ignora linhas em branco e comentarios, remove duplicatas na ordem', () => {
    const text = 'admin\n\n# comentario\nlogin\nadmin\n  docs  \n'
    expect(parseWordlist(text)).toEqual(['admin', 'login', 'docs'])
  })

  it('retorna vazio para texto so com comentarios/espacos', () => {
    expect(parseWordlist('  \n# so comentario\n')).toEqual([])
  })
})
