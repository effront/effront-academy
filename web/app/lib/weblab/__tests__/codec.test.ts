import { describe, expect, it } from 'vitest'
import {
  applyCodec,
  codecOps,
  decodeBase64,
  decodeHtml,
  decodeUrl,
  encodeBase64,
  encodeHtml,
  encodeUrl
} from '../codec'

describe('codec base64', () => {
  it('faz roundtrip de texto UTF-8', () => {
    const texto = 'injeção: ação & ç <ok>'
    expect(decodeBase64(encodeBase64(texto))).toBe(texto)
  })

  it('casa com vetor conhecido', () => {
    expect(encodeBase64('admin')).toBe('YWRtaW4=')
    expect(decodeBase64('YWRtaW4=')).toBe('admin')
  })
})

describe('codec url', () => {
  it('codifica e decodifica payload', () => {
    expect(encodeUrl('<script> a&b')).toBe('%3Cscript%3E%20a%26b')
    expect(decodeUrl('%3Cscript%3E%20a%26b')).toBe('<script> a&b')
  })

  it('faz roundtrip do payload de injection', () => {
    const payload = '\' OR \'1\'=\'1'
    expect(decodeUrl(encodeUrl(payload))).toBe(payload)
  })
})

describe('codec html', () => {
  it('escapa caracteres perigosos', () => {
    expect(encodeHtml('<script>alert(1)</script>')).toBe('&lt;script&gt;alert(1)&lt;/script&gt;')
  })

  it('decodifica entidades nomeadas e numericas', () => {
    expect(decodeHtml('&lt;b&gt;x&amp;y&#39;z&#x41;')).toBe('<b>x&y\'zA')
  })

  it('mantem entidade desconhecida intacta', () => {
    expect(decodeHtml('&naoexiste;')).toBe('&naoexiste;')
  })
})

describe('applyCodec', () => {
  it('expoe as operacoes da allowlist', () => {
    expect(codecOps().map(op => op.id).sort()).toEqual(['base64', 'html', 'url'])
  })

  it('devolve ok para entrada valida', () => {
    const result = applyCodec('base64', 'encode', 'admin')
    expect(result).toEqual({ ok: true, value: 'YWRtaW4=' })
  })

  it('devolve erro para base64 invalido no decode', () => {
    const result = applyCodec('base64', 'decode', '@@@ invalido @@@')
    expect(result.ok).toBe(false)
  })

  it('devolve erro para url malformada no decode', () => {
    const result = applyCodec('url', 'decode', '%E0%A4%A')
    expect(result.ok).toBe(false)
  })

  it('rejeita operacao fora da allowlist', () => {
    const result = applyCodec('rot13', 'encode', 'x')
    expect(result.ok).toBe(false)
  })
})
