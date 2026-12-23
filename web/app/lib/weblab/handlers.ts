// Operacoes de handler - allowlist fechada. Cada funcao e pura: recebe a
// operacao + um contexto somente-leitura e devolve um OpOutcome descrevendo os
// efeitos (resposta terminal, variaveis, cookies, mutacoes de estado). Quem
// aplica os efeitos ao estado e o VirtualServer (engine.ts), nunca estas
// funcoes. Nenhuma delas usa eval/Function/import.

import type {
  CheckSessionOp,
  ClearCookieOp,
  DbDeleteOp,
  DbFindOp,
  DbInsertOp,
  DbUpdateOp,
  FailResponse,
  HandlerOp,
  JsonValue,
  ListBinding,
  OobEmitOp,
  RenderTemplateOp,
  RespondOp,
  Row,
  SetCookieOp,
  VirtualResponse,
  WhereClause
} from './types'
import { interpolate, type RefResolver } from './template'

export type VarValue = JsonValue | Row | Row[]

export interface CookieDirective {
  name: string
  value: string | null
  httpOnly?: boolean
  path?: string
}

export interface MutationIntent {
  kind: 'insert' | 'update' | 'delete'
  table: string
  row?: Row
  where?: Map<string, string>
  set?: Map<string, JsonValue>
}

export interface SessionDirective {
  create?: { id: string, data: Row }
  destroyCookieValue?: string | null
}

export interface OobIntent {
  target: string
  label?: string
}

export interface OpOutcome {
  response?: VirtualResponse
  vars?: Array<[string, VarValue]>
  cookies?: CookieDirective[]
  mutation?: MutationIntent
  session?: SessionDirective
  oob?: OobIntent
}

export interface HandlerContext {
  resolve: RefResolver
  tables: ReadonlyMap<string, Row[]>
  sessions: ReadonlyMap<string, Row>
  cookies: ReadonlyMap<string, string>
  templates: ReadonlyMap<string, string>
  genId: () => string
  itemResolver: (row: Row) => RefResolver
}

function rowFieldString(row: Row, field: string): string {
  const value = row.get(field)
  if (value === undefined || value === null) return ''
  return String(value)
}

// Compara uma linha com um where ja resolvido (igualdade textual de campos).
export function rowMatches(row: Row, where: ReadonlyMap<string, string>): boolean {
  for (const [field, expected] of where) {
    if (rowFieldString(row, field) !== expected) return false
  }
  return true
}

function resolveWhere(where: WhereClause, resolve: RefResolver): Map<string, string> {
  const resolved = new Map<string, string>()
  for (const [field, template] of Object.entries(where)) {
    resolved.set(field, interpolate(template, resolve))
  }
  return resolved
}

function resolveValues(values: Record<string, string>, resolve: RefResolver): Map<string, JsonValue> {
  const resolved = new Map<string, JsonValue>()
  for (const [field, template] of Object.entries(values)) {
    resolved.set(field, interpolate(template, resolve))
  }
  return resolved
}

function failToResponse(fail: FailResponse, ctx: HandlerContext): VirtualResponse {
  if (fail.redirect) {
    return { status: fail.status ?? 302, headers: { Location: fail.redirect }, body: '' }
  }
  const body = renderBody({ template: fail.template, body: fail.body }, ctx)
  return { status: fail.status ?? 401, headers: { 'Content-Type': 'text/html' }, body }
}

// Renderiza corpo HTML a partir de template nomeado ou body literal, com
// suporte opcional a uma lista (iteracao bounded sobre linhas).
function renderBody(spec: { template?: string, body?: string, list?: ListBinding }, ctx: HandlerContext): string {
  let resolve = ctx.resolve
  if (spec.list) {
    const list = spec.list
    const rows = asRows(ctx.resolve(list.var))
    const fragments = rows.map(row => interpolate(list.item_template, ctx.itemResolver(row)))
    const joined = fragments.join('')
    const into = list.into
    resolve = ref => (ref === into ? joined : ctx.resolve(ref))
  }
  if (spec.template) {
    const tpl = ctx.templates.get(spec.template) ?? ''
    return interpolate(tpl, resolve)
  }
  return interpolate(spec.body ?? '', resolve)
}

function asRows(value: unknown): Row[] {
  if (Array.isArray(value)) return value.filter((item): item is Row => item instanceof Map)
  return []
}

// --- operacoes -------------------------------------------------------------

function handleCheckSession(op: CheckSessionOp, ctx: HandlerContext): OpOutcome {
  const cookieValue = ctx.cookies.get(op.cookie)
  const session = cookieValue ? ctx.sessions.get(cookieValue) : undefined
  if (!session) return { response: failToResponse(op.on_fail, ctx) }
  return { vars: [[op.as, session]] }
}

function handleSetCookie(op: SetCookieOp, ctx: HandlerContext): OpOutcome {
  if (op.session) {
    const id = ctx.genId()
    const data = resolveValues(op.session, ctx.resolve)
    const row: Row = new Map<string, JsonValue>(data)
    row.set('id', id)
    const vars: Array<[string, VarValue]> = op.as ? [[op.as, row]] : []
    return {
      session: { create: { id, data: row } },
      cookies: [{ name: op.name, value: id, httpOnly: op.http_only, path: op.path }],
      vars
    }
  }
  const value = interpolate(op.value ?? '', ctx.resolve)
  return { cookies: [{ name: op.name, value, httpOnly: op.http_only, path: op.path }] }
}

function handleClearCookie(op: ClearCookieOp, ctx: HandlerContext): OpOutcome {
  const destroyCookieValue = op.destroy_session ? (ctx.cookies.get(op.name) ?? null) : undefined
  return {
    cookies: [{ name: op.name, value: null }],
    session: destroyCookieValue !== undefined ? { destroyCookieValue } : undefined
  }
}

function handleDbFind(op: DbFindOp, ctx: HandlerContext): OpOutcome {
  const rows = ctx.tables.get(op.table) ?? []
  const where = resolveWhere(op.where, ctx.resolve)
  const matched = rows.filter(row => rowMatches(row, where))
  if (op.on_empty && matched.length === 0) {
    return { response: failToResponse(op.on_empty, ctx) }
  }
  const value: VarValue = op.single ? (matched[0] ?? null) : matched
  return { vars: [[op.as, value]] }
}

function handleDbInsert(op: DbInsertOp, ctx: HandlerContext): OpOutcome {
  const values = resolveValues(op.values, ctx.resolve)
  const row: Row = new Map<string, JsonValue>(values)
  if (!row.has('id')) row.set('id', ctx.genId())
  const vars: Array<[string, VarValue]> = op.as ? [[op.as, row]] : []
  return { mutation: { kind: 'insert', table: op.table, row }, vars }
}

function handleDbUpdate(op: DbUpdateOp, ctx: HandlerContext): OpOutcome {
  const where = resolveWhere(op.where, ctx.resolve)
  const set = resolveValues(op.set, ctx.resolve)
  return { mutation: { kind: 'update', table: op.table, where, set } }
}

function handleDbDelete(op: DbDeleteOp, ctx: HandlerContext): OpOutcome {
  const where = resolveWhere(op.where, ctx.resolve)
  return { mutation: { kind: 'delete', table: op.table, where } }
}

function handleRenderTemplate(op: RenderTemplateOp, ctx: HandlerContext): OpOutcome {
  const body = renderBody({ template: op.template, list: op.list }, ctx)
  return { response: { status: op.status ?? 200, headers: { 'Content-Type': 'text/html' }, body } }
}

function handleOobEmit(op: OobEmitOp, ctx: HandlerContext): OpOutcome {
  return { oob: { target: interpolate(op.target, ctx.resolve), label: op.label } }
}

function handleRespond(op: RespondOp, ctx: HandlerContext): OpOutcome {
  if (op.redirect) {
    const headers = { ...(op.headers ?? {}), Location: op.redirect }
    return { response: { status: op.status, headers, body: '' } }
  }
  const body = renderBody({ template: op.template, body: op.body, list: op.list }, ctx)
  const headers = { 'Content-Type': 'text/html', ...(op.headers ?? {}) }
  return { response: { status: op.status, headers, body } }
}

// Dispatch por op (allowlist fechada). Qualquer op desconhecida vira erro
// explicito, nunca execucao arbitraria.
export function runOp(op: HandlerOp, ctx: HandlerContext): OpOutcome {
  switch (op.op) {
    case 'check_session': return handleCheckSession(op, ctx)
    case 'set_cookie': return handleSetCookie(op, ctx)
    case 'clear_cookie': return handleClearCookie(op, ctx)
    case 'db_find': return handleDbFind(op, ctx)
    case 'db_insert': return handleDbInsert(op, ctx)
    case 'db_update': return handleDbUpdate(op, ctx)
    case 'db_delete': return handleDbDelete(op, ctx)
    case 'render_template': return handleRenderTemplate(op, ctx)
    case 'respond': return handleRespond(op, ctx)
    case 'oob_emit': return handleOobEmit(op, ctx)
    default: {
      const unknown = op as { op?: string }
      throw new Error(`WebLab: operacao de handler nao permitida: ${String(unknown.op)}`)
    }
  }
}
