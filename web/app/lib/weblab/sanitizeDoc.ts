// Perfil de sanitizacao proprio do WebLab. Diferente de `useSanitize` (que e
// para markdown de aula e proibe iframe/estruturas): aqui o documento simula um
// site, entao estrutura e formularios sao permitidos, mas tudo que executa ou
// carrega recurso externo e bloqueado. O JS do runner so entra depois, injetado
// pelo proprio runner e autorizado por nonce na CSP do srcdoc, nunca pelo pack.

import DOMPurify from 'dompurify'

export const WEBLAB_PROFILE = {
  // Nenhum script/estilo/recurso externo pode vir do conteudo do lab.
  FORBID_TAGS: ['script', 'style', 'iframe', 'object', 'embed', 'link', 'base', 'meta'],
  // Belt-and-suspenders sobre o filtro padrao do DOMPurify para handlers inline.
  FORBID_ATTR: [
    'onerror', 'onload', 'onclick', 'onmouseover', 'onmouseout',
    'onfocus', 'onblur', 'onsubmit', 'onchange', 'oninput',
    'onkeydown', 'onkeyup', 'onkeypress'
  ],
  ALLOW_DATA_ATTR: false
}

interface Purifier {
  sanitize: (html: string, config?: object) => string
  isSupported?: boolean
}

type PurifierFactory = Purifier & ((window: unknown) => Purifier)

// O export default do DOMPurify so vira uma instancia funcional quando ha um
// `window` no momento do import. Em ambientes onde o window aparece depois
// (happy-dom nos testes, hidratacao), ligamos a instancia tardiamente.
let cached: Purifier | null = null

function getPurifier(): Purifier | null {
  if (cached) return cached
  if (typeof window === 'undefined') return null
  const factory = DOMPurify as unknown as PurifierFactory
  cached = factory.isSupported ? factory : factory(window)
  return cached
}

export function sanitizeDoc(html: string): string {
  const purify = getPurifier()
  if (!purify) return ''
  // codacy:ignore
  return purify.sanitize(html, WEBLAB_PROFILE)
}
