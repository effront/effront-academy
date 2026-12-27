// Loader de spec de WebLab. No B1 le de fixtures locais tipadas (schema v1);
// a assinatura (async, por slug) ja prepara o caminho para, no B2/B3, ler do
// pack/API sem mexer no motor. Usa importacao estatica (nunca a forma dinamica,
// proibida em lib/weblab pelo guard anti-execucao).

import { WEBLAB_SCHEMA_VERSION, type WebLabSpec } from './types'
import lojaIdor from './fixtures/loja-idor.json'
import bancoSqli from './fixtures/banco-sqli.json'
import blogXss from './fixtures/blog-xss.json'
import docsInterno from './fixtures/docs-interno.json'
import arquivosLfi from './fixtures/arquivos-lfi.json'
import painelCmdi from './fixtures/painel-cmdi.json'
import renderSsti from './fixtures/render-ssti.json'
import importadorXxe from './fixtures/importador-xxe.json'
import portalRedirect from './fixtures/portal-redirect.json'
import ssrfNuvem from './fixtures/ssrf-nuvem.json'
import portalCorp from './fixtures/portal-corp.json'
import portalRh from './fixtures/portal-rh.json'
import apiTokens from './fixtures/api-tokens.json'
import intranetCsrf from './fixtures/intranet-csrf.json'
import saasPerfil from './fixtures/saas-perfil.json'
import webmailReset from './fixtures/webmail-reset.json'
import corpApi from './fixtures/corp-api.json'
import introWeb from './fixtures/intro-web.json'
import descobertaRotas from './fixtures/descoberta-rotas.json'
import vazamentoDados from './fixtures/vazamento-dados.json'
import apiGraphql from './fixtures/api-graphql.json'
import cachePoison from './fixtures/cache-poison.json'
import chatIa from './fixtures/chat-ia.json'
import uploadInseguro from './fixtures/upload-inseguro.json'
import deserialInsegura from './fixtures/deserial-insegura.json'
import introHttp from './fixtures/intro-http.json'
import redeTcpip from './fixtures/rede-tcpip.json'
import bancoSqliBlind from './fixtures/banco-sqli-blind.json'
import reconSubdominios from './fixtures/recon-subdominios.json'

const FIXTURES = new Map<string, unknown>([
  ['loja-idor', lojaIdor],
  ['banco-sqli', bancoSqli],
  ['blog-xss', blogXss],
  ['docs-interno', docsInterno],
  ['arquivos-lfi', arquivosLfi],
  ['painel-cmdi', painelCmdi],
  ['render-ssti', renderSsti],
  ['importador-xxe', importadorXxe],
  ['portal-redirect', portalRedirect],
  ['ssrf-nuvem', ssrfNuvem],
  ['portal-corp', portalCorp],
  ['portal-rh', portalRh],
  ['api-tokens', apiTokens],
  ['intranet-csrf', intranetCsrf],
  ['saas-perfil', saasPerfil],
  ['webmail-reset', webmailReset],
  ['corp-api', corpApi],
  ['intro-web', introWeb],
  ['descoberta-rotas', descobertaRotas],
  ['vazamento-dados', vazamentoDados],
  ['api-graphql', apiGraphql],
  ['cache-poison', cachePoison],
  ['chat-ia', chatIa],
  ['upload-inseguro', uploadInseguro],
  ['deserial-insegura', deserialInsegura],
  ['intro-http', introHttp],
  ['rede-tcpip', redeTcpip],
  ['banco-sqli-blind', bancoSqliBlind],
  ['recon-subdominios', reconSubdominios]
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
