// Loader de spec de WebLab. No B1 le de fixtures locais tipadas (schema v1);
// a assinatura (async, por slug) ja prepara o caminho para, no B2/B3, ler do
// pack/API sem mexer no motor. Usa importacao estatica (nunca a forma dinamica,
// proibida em lib/weblab pelo guard anti-execucao).

import { WEBLAB_SCHEMA_VERSION, type WebLabSpec } from './types'
import lojaIdor from './fixtures/loja-idor.json'
import bancoSqli from './fixtures/banco-sqli.json'
import blogXss from './fixtures/blog-xss.json'
import docsInterno from './fixtures/docs-interno.json'

const FIXTURES = new Map<string, unknown>([
  ['loja-idor', lojaIdor],
  ['banco-sqli', bancoSqli],
  ['blog-xss', blogXss],
  ['docs-interno', docsInterno]
])

function parseSpec(raw: unknown): WebLabSpec {
  const spec = raw as Partial<WebLabSpec>
  if (spec.schema_version !== WEBLAB_SCHEMA_VERSION) {
    throw new Error(`WebLab: schema_version nao suportado: ${String(spec.schema_version)}`)
  }
  if (!spec.site || !Array.isArray(spec.routes)) {
    throw new Error('WebLab: spec invalido (site/routes ausentes)')
  }
  return spec as WebLabSpec
}

export function loadWebLabSpec(slug: string): Promise<WebLabSpec> {
  const raw = FIXTURES.get(slug)
  if (!raw) return Promise.reject(new Error(`WebLab: spec nao encontrado para "${slug}"`))
  try {
    return Promise.resolve(parseSpec(raw))
  } catch (error) {
    return Promise.reject(error instanceof Error ? error : new Error(String(error)))
  }
}

export function listWebLabSlugs(): string[] {
  return [...FIXTURES.keys()]
}
