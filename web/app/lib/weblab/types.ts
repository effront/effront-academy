// Tipos do motor declarativo do WebLab (schema v1 - FECHADO).
//
// Todo o comportamento de um site simulado vem destes dados, nunca de codigo
// executavel do pack. O motor interpreta `routes[].handler` como uma lista de
// operacoes de uma allowlist fechada (ver handlers.ts), sem eval/Function/import.
//
// -------------------------------------------------------------------------
// SCHEMA v1 - CONTRATO (nao quebrar; mudancas incompativeis = v2)
// -------------------------------------------------------------------------
// Uma spec e um JSON com:
//   schema_version : literal 1.
//   site           : hostname, title, entry_path e initial_state (tables +
//                    sessions). Esse e o estado inicial restaurado a cada reset.
//   routes[]       : casadas por primeiro-match (metodo + path + matchers).
//                    path suporta `:param`; sem regex (sem ReDoS).
//   templates      : HTML nomeado, interpolado com {{var}} (escapado) e
//                    {{{var}}} (cru - so para fragmentos ja produzidos pelo
//                    motor, ex: listas; usar cru em entrada do usuario e a
//                    propria vuln de XSS declarada do lab).
//   objectives[]   : metas hunt/fix/retest (declarativas no B1/B2).
//   assets?        : mapa de recursos estaticos (reservado).
//   i18n?          : textos do runner por chave.
//
// Operacoes de handler permitidas (allowlist fechada, ver HandlerOp):
//   check_session, set_cookie, clear_cookie, db_find, db_insert, db_update,
//   db_delete, render_template, respond, oob_emit.
// Um WhereClause vazio ({}) casa TODAS as linhas - util para simular uma
// consulta sem filtro (ex: SQLi que torna o WHERE sempre verdadeiro).
//
// Qualquer campo fora deste contrato e ignorado pelo motor. Autoria completa em
// devdocs/weblab-autoria.md.
// -------------------------------------------------------------------------

// Versao de schema atualmente suportada pelo motor. loadWebLabSpec rejeita
// specs com outro valor.
export const WEBLAB_SCHEMA_VERSION = 1 as const

export type JsonValue
  = | string
    | number
    | boolean
    | null
    | JsonValue[]
    | { [key: string]: JsonValue }

// Linha de tabela ou sessao em memoria. Mantida como Map para evitar acesso por
// colchete com chave dinamica (padrao que o Codacy marca como injection sink).
export type Row = Map<string, JsonValue>

// ---------------------------------------------------------------------------
// Spec (formato JSON persistido em fixtures/<slug>.json e, no futuro, no pack)
// ---------------------------------------------------------------------------

export interface WebLabSpec {
  schema_version: 1
  site: WebLabSite
  routes: WebLabRoute[]
  templates: Record<string, string>
  objectives: WebLabObjective[]
  assets?: Record<string, string>
  i18n?: Record<string, string>
}

export interface WebLabSite {
  hostname: string
  title: string
  entry_path: string
  // Servicos/portas declarados para o scanner estilo OhmZ (opcional). Sem rede
  // real: e so dado para o app de scan renderizar. Se ausente, o scanner usa um
  // padrao derivado do host (HTTP/HTTPS).
  services?: WebLabService[]
  initial_state: {
    tables: Record<string, Array<Record<string, JsonValue>>>
    sessions: Record<string, Record<string, JsonValue>>
  }
}

export interface WebLabService {
  port: number
  proto?: string
  service?: string
  state?: 'open' | 'closed' | 'filtered'
  banner?: string
}

export type HttpMethod = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE'

export interface WebLabRoute {
  method: HttpMethod | HttpMethod[]
  path: string
  // Condicoes adicionais de casamento (alem de metodo e path). Primeiro-match.
  match?: RouteMatchers
  handler: HandlerOp[]
}

export interface RouteMatchers {
  query?: Record<string, string>
  header?: Record<string, string>
  cookie?: Record<string, string>
  body?: Record<string, string>
}

// ---------------------------------------------------------------------------
// Operacoes de handler (allowlist fechada)
// ---------------------------------------------------------------------------

export type HandlerOp
  = | CheckSessionOp
    | SetCookieOp
    | ClearCookieOp
    | DbFindOp
    | DbInsertOp
    | DbUpdateOp
    | DbDeleteOp
    | RenderTemplateOp
    | RespondOp
    | OobEmitOp

export interface FailResponse {
  status?: number
  redirect?: string
  template?: string
  body?: string
}

export interface CheckSessionOp {
  op: 'check_session'
  cookie: string
  as: string
  on_fail: FailResponse
}

export interface SetCookieOp {
  op: 'set_cookie'
  name: string
  // Forma 1: cookie simples com valor interpolado.
  value?: string
  // Forma 2: cria uma sessao com os dados resolvidos, gera um id e usa esse id
  // como valor do cookie. O id previsivel/valor em claro e a propria vuln
  // declarada do lab, nunca comportamento real do runtime.
  session?: Record<string, string>
  http_only?: boolean
  path?: string
  as?: string
}

export interface ClearCookieOp {
  op: 'clear_cookie'
  name: string
  // Remove tambem a sessao associada ao valor atual do cookie.
  destroy_session?: boolean
}

export interface WhereClause {
  // chave = campo da linha; valor = template interpolavel (ex: "{{params.id}}").
  [field: string]: string
}

export interface DbFindOp {
  op: 'db_find'
  table: string
  where: WhereClause
  as: string
  single?: boolean
  // Resposta terminal quando nada casa (ex: credenciais invalidas no login,
  // recurso inexistente). Sem isso a execucao segue com a variavel vazia.
  on_empty?: FailResponse
}

export interface DbInsertOp {
  op: 'db_insert'
  table: string
  values: Record<string, string>
  as?: string
}

export interface DbUpdateOp {
  op: 'db_update'
  table: string
  where: WhereClause
  set: Record<string, string>
}

export interface DbDeleteOp {
  op: 'db_delete'
  table: string
  where: WhereClause
}

export interface ListBinding {
  // Nome da variavel (lista de linhas) a iterar.
  var: string
  // Template de item (HTML com {{campo}} escapado), repetido por linha.
  item_template: string
  // Variavel de saida (HTML concatenado), referenciada como {{{into}}} no template.
  into: string
}

export interface RenderTemplateOp {
  op: 'render_template'
  template: string
  status?: number
  list?: ListBinding
}

export interface RespondOp {
  op: 'respond'
  status: number
  template?: string
  body?: string
  redirect?: string
  headers?: Record<string, string>
  list?: ListBinding
}

// Emite um "hit" OOB (out-of-band) para o Collaborator quando o alvo resolvido
// aponta para o dominio de collaborator da sessao. NAO faz rede real: e apenas
// um registro em memoria que o app Collaborator le. Modela SSRF e vulns cegas -
// um handler que busca uma URL fornecida pelo usuario (webhook/importar/preview)
// coloca `oob_emit` com target "{{body.url}}". Se o usuario apontar para o seu
// dominio de collaborator, o hit aparece.
export interface OobEmitOp {
  op: 'oob_emit'
  // Template que resolve para a URL/host fornecido (ex: "{{body.url}}").
  target: string
  // Rotulo do evento mostrado no Collaborator (ex: "webhook", "image-fetch").
  label?: string
}

// Hit OOB registrado pelo VirtualServer e lido pelo app Collaborator.
export interface OobHit {
  seq: number
  label: string
  host: string
  path: string
}

// ---------------------------------------------------------------------------
// Objetivos (hunt -> fix -> retest). No B1 sao declarativos; a integracao com
// task_submissions e o toggle de estado de vuln ficam para B2/B3.
// ---------------------------------------------------------------------------

export interface WebLabObjective {
  // 'request': resolvido ao fazer uma requisicao que bate com o assert.
  // 'discovery': o aluno precisa DESCOBRIR a rota (ex: via Fuzzer) - a dica nao
  // revela o path, so orienta a usar a ferramenta.
  id: string
  kind: 'request' | 'discovery'
  title: string
  description?: string
  assert: ObjectiveAssert
  // Estado da vuln para o ciclo hunt/fix/retest (reservado para B2).
  vuln_state?: 'open' | 'fixed'
}

export interface ObjectiveAssert {
  method?: string
  path?: string
  status?: number
  body_includes?: string
}

// ---------------------------------------------------------------------------
// Transporte virtual (agnostico de HTTP real, para migrar handlers ao servidor)
// ---------------------------------------------------------------------------

export interface VirtualRequest {
  method: string
  // Caminho com ou sem query string (ex: "/orders/1?tab=info").
  path: string
  headers?: Record<string, string>
  body?: Record<string, string>
}

export interface VirtualResponse {
  status: number
  headers: Record<string, string>
  body: string
  // Hops de redirecionamento seguidos internamente (para o historico do proxy).
  redirect_chain?: Array<{ status: number, path: string }>
}

export interface TranscriptEntry {
  id: string
  method: string
  path: string
  status: number
  request_body?: Record<string, string>
  response_headers: Record<string, string>
  response_body: string
  // Origem da requisicao no proxy (Browser/Repeater/Intruder/Fuzzer/Terminal).
  // Opcional por retrocompatibilidade: entradas antigas assumem Browser.
  source?: string
  timestamp: number
}
