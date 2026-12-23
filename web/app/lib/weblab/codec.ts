// Codec local do Decoder do proxy didatico. Tudo puro e client-side: nenhuma
// chamada de rede, nenhum eval. Base64 e UTF-8 seguro (via TextEncoder), url usa
// as primitivas nativas e html reusa o escape do proprio motor.
//
// Vive em lib/weblab e por isso e varrido pelo guard anti-execucao (noExec):
// sem eval, sem new Function, sem import dinamico.

import { escapeHtml } from './template'

export type CodecError = { ok: false, error: string }
export type CodecOk = { ok: true, value: string }
export type CodecResult = CodecOk | CodecError

// --- base64 (UTF-8 seguro) -------------------------------------------------

export function encodeBase64(input: string): string {
  const bytes = new TextEncoder().encode(input)
  let binary = ''
  for (const byte of bytes) binary += String.fromCharCode(byte)
  return btoa(binary)
}

export function decodeBase64(input: string): string {
  const binary = atob(input.trim())
  const bytes = Uint8Array.from(binary, char => char.charCodeAt(0))
  return new TextDecoder().decode(bytes)
}

// --- url --------------------------------------------------------------------

export function encodeUrl(input: string): string {
  return encodeURIComponent(input)
}

export function decodeUrl(input: string): string {
  return decodeURIComponent(input)
}

// --- html -------------------------------------------------------------------

export function encodeHtml(input: string): string {
  return escapeHtml(input)
}

// Entidades nomeadas mais comuns. Map (nunca Record com indice) por conta do
// padrao de injection sink que o Codacy marca.
const NAMED_ENTITIES = new Map<string, string>([
  ['amp', '&'],
  ['lt', '<'],
  ['gt', '>'],
  ['quot', '"'],
  ['apos', '\''],
  ['nbsp', '\u00a0']
])

// Padroes sem aninhamento de quantificador (sem risco de ReDoS).
const NUMERIC_DEC = /&#(\d+);/g
const NUMERIC_HEX = /&#x([0-9a-fA-F]+);/g
const NAMED = /&([a-zA-Z]+);/g

function fromCodePoint(code: number): string {
  if (!Number.isFinite(code) || code < 0 || code > 0x10ffff) return ''
  return String.fromCodePoint(code)
}

export function decodeHtml(input: string): string {
  return input
    .replace(NUMERIC_HEX, (_m, hex: string) => fromCodePoint(parseInt(hex, 16)))
    .replace(NUMERIC_DEC, (_m, dec: string) => fromCodePoint(parseInt(dec, 10)))
    .replace(NAMED, (match, name: string) => NAMED_ENTITIES.get(name.toLowerCase()) ?? match)
}

// --- operacoes do Decoder (allowlist em Map, nunca indice dinamico) ---------

export interface CodecOp {
  id: string
  label: string
  encode: (input: string) => string
  decode: (input: string) => string
}

const OPS = new Map<string, CodecOp>([
  ['base64', { id: 'base64', label: 'Base64', encode: encodeBase64, decode: decodeBase64 }],
  ['url', { id: 'url', label: 'URL', encode: encodeUrl, decode: decodeUrl }],
  ['html', { id: 'html', label: 'HTML', encode: encodeHtml, decode: decodeHtml }]
])

export function codecOps(): CodecOp[] {
  return [...OPS.values()]
}

// Aplica uma operacao protegendo contra entradas invalidas (ex: base64/url
// malformado). Nunca lanca: devolve um resultado discriminado.
export function applyCodec(opId: string, mode: 'encode' | 'decode', input: string): CodecResult {
  const op = OPS.get(opId)
  if (!op) return { ok: false, error: `Operacao desconhecida: ${opId}` }
  try {
    return { ok: true, value: mode === 'encode' ? op.encode(input) : op.decode(input) }
  } catch {
    return { ok: false, error: `Entrada invalida para ${op.label} (${mode === 'encode' ? 'encode' : 'decode'})` }
  }
}
