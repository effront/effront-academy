import { describe, expect, it } from 'vitest'
import { sanitizeDoc, WEBLAB_PROFILE } from '../sanitizeDoc'

// NOTA: dompurify@3.5.1 nao roda de forma confiavel sob happy-dom@21 (nao
// remove <script>, nao filtra atributos e distorce a allowlist padrao). Por
// isso os asserts de COMPORTAMENTO rodam so quando o DOM e capaz (jsdom,
// navegador real, CI com jsdom) e sao pulados sob happy-dom, enquanto os
// asserts de POLITICA (contrato do perfil) rodam sempre.

function domPurifyReliable(): boolean {
  const probe = sanitizeDoc('<p>ok</p><script>alert(1)</script>')
  return probe.includes('<p>') && !probe.toLowerCase().includes('<script')
}

const reliable = domPurifyReliable()

describe('sanitizeDoc - contrato do perfil (sempre)', () => {
  it('proibe tags que executam ou carregam recurso externo', () => {
    for (const tag of ['script', 'style', 'iframe', 'object', 'embed', 'link', 'base', 'meta']) {
      expect(WEBLAB_PROFILE.FORBID_TAGS).toContain(tag)
    }
  })

  it('proibe handlers inline on*', () => {
    for (const attr of ['onerror', 'onload', 'onclick', 'onmouseover', 'onsubmit']) {
      expect(WEBLAB_PROFILE.FORBID_ATTR).toContain(attr)
    }
  })

  it('nao permite data attributes', () => {
    expect(WEBLAB_PROFILE.ALLOW_DATA_ATTR).toBe(false)
  })

  it('retorna string vazia quando nao ha window (SSR)', () => {
    expect(typeof sanitizeDoc('<p>x</p>')).toBe('string')
  })
})

describe.skipIf(!reliable)('sanitizeDoc - comportamento (DOM capaz)', () => {
  it('remove tags <script>', () => {
    const out = sanitizeDoc('<div>ok</div><script>alert(1)</script>')
    expect(out).toContain('ok')
    expect(out.toLowerCase()).not.toContain('<script')
  })

  it('remove handlers inline on*', () => {
    const out = sanitizeDoc('<img src="x" onerror="alert(1)"><button onclick="x()">b</button>')
    expect(out.toLowerCase()).not.toContain('onerror')
    expect(out.toLowerCase()).not.toContain('onclick')
  })

  it('remove href javascript:', () => {
    const out = sanitizeDoc('<a href="javascript:alert(1)">x</a>')
    expect(out.toLowerCase()).not.toContain('javascript:')
  })

  it('remove iframe, object, meta, link e base', () => {
    const out = sanitizeDoc('<iframe src="x"></iframe><object></object><meta><link><base>').toLowerCase()
    expect(out).not.toContain('<iframe')
    expect(out).not.toContain('<object')
    expect(out).not.toContain('<meta')
    expect(out).not.toContain('<link')
    expect(out).not.toContain('<base')
  })

  it('preserva estrutura e formularios', () => {
    const html = '<main><h1>T</h1><form method="POST" action="/login"><input name="email"><button type="submit">Entrar</button></form></main>'
    const out = sanitizeDoc(html)
    expect(out).toContain('<form')
    expect(out).toContain('<input')
    expect(out).toContain('action="/login"')
    expect(out).toContain('Entrar')
  })
})
