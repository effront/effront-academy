// VirtualServer: estado em memoria (tables/sessions/cookieJar) + despacho
// declarativo de requisicoes. Sintono e deterministico. Contem ZERO
// eval/Function/import - todo comportamento vem de dados (routes[].handler).

import { findRoute, type MatchInput } from './router'
import {
  rowMatches,
  runOp,
  type CookieDirective,
  type HandlerContext,
  type MutationIntent,
  type SessionDirective,
  type VarValue
} from './handlers'
import type { HandlerOp, JsonValue, Row, VirtualRequest, VirtualResponse, WebLabSpec } from './types'

const MAX_REDIRECTS = 5

export interface VirtualServerOptions {
  idGenerator?: () => string
}

function safeDecode(value: string): string {
  try {
    return decodeURIComponent(value)
  } catch {
    return value
  }
}

function toRow(obj: Record<string, JsonValue>): Row {
  return new Map<string, JsonValue>(Object.entries(obj))
}

function parseUrl(path: string): { pathname: string, query: Map<string, string> } {
  const queryIndex = path.indexOf('?')
  if (queryIndex === -1) return { pathname: path, query: new Map() }
  const pathname = path.slice(0, queryIndex)
  const query = new Map<string, string>()
  for (const pair of path.slice(queryIndex + 1).split('&')) {
    if (!pair) continue
    const eq = pair.indexOf('=')
    const key = eq === -1 ? pair : pair.slice(0, eq)
    const value = eq === -1 ? '' : pair.slice(eq + 1)
    query.set(safeDecode(key), safeDecode(value))
  }
  return { pathname, query }
}

function toStringMap(obj: Record<string, string> | undefined): Map<string, string> {
  const map = new Map<string, string>()
  if (!obj) return map
  for (const [key, value] of Object.entries(obj)) map.set(key, value)
  return map
}

function makeResolver(scope: Map<string, unknown>) {
  return (ref: string): unknown => {
    const parts = ref.split('.')
    let node: unknown = scope.get(parts[0] ?? '')
    for (let i = 1; i < parts.length; i++) {
      if (node instanceof Map) node = node.get(parts[i])
      else return undefined
    }
    return node
  }
}

function makeItemResolver(base: (ref: string) => unknown, row: Row) {
  return (ref: string): unknown => {
    const parts = ref.split('.')
    const head = parts[0] ?? ''
    if (!row.has(head)) return base(ref)
    let node: unknown = row.get(head)
    for (let i = 1; i < parts.length; i++) {
      if (node instanceof Map) node = node.get(parts[i])
      else return undefined
    }
    return node
  }
}

function isRedirect(response: VirtualResponse): boolean {
  return response.status >= 300 && response.status < 400 && typeof response.headers.Location === 'string'
}

export class VirtualServer {
  private readonly spec: WebLabSpec
  private readonly idGenerator: () => string
  private tables = new Map<string, Row[]>()
  private sessions = new Map<string, Row>()
  private cookieJar = new Map<string, string>()
  private templates = new Map<string, string>()
  private counter = 0

  constructor(spec: WebLabSpec, options: VirtualServerOptions = {}) {
    this.spec = spec
    this.idGenerator = options.idGenerator ?? (() => `id-${++this.counter}`)
    this.reset()
  }

  reset(): void {
    this.counter = 0
    this.cookieJar = new Map()
    this.tables = new Map()
    this.sessions = new Map()
    this.templates = new Map()
    for (const [name, rows] of Object.entries(this.spec.site.initial_state.tables)) {
      this.tables.set(name, rows.map(toRow))
    }
    for (const [id, data] of Object.entries(this.spec.site.initial_state.sessions)) {
      this.sessions.set(id, toRow(data))
    }
    for (const [name, tpl] of Object.entries(this.spec.templates)) {
      this.templates.set(name, tpl)
    }
  }

  get entryPath(): string {
    return this.spec.site.entry_path
  }

  get hostname(): string {
    return this.spec.site.hostname
  }

  handle(request: VirtualRequest): VirtualResponse {
    let current = request
    const chain: Array<{ status: number, path: string }> = []
    for (let hop = 0; hop <= MAX_REDIRECTS; hop++) {
      const response = this.dispatch(current)
      const location = response.headers.Location
      if (isRedirect(response) && location) {
        chain.push({ status: response.status, path: location })
        current = { method: 'GET', path: location }
        continue
      }
      if (chain.length) response.redirect_chain = chain
      return response
    }
    return { status: 508, headers: { 'Content-Type': 'text/html' }, body: 'Loop de redirecionamento detectado' }
  }

  private dispatch(request: VirtualRequest): VirtualResponse {
    const { pathname, query } = parseUrl(request.path)
    const headers = toStringMap(request.headers)
    const body = toStringMap(request.body)
    const input: MatchInput = {
      method: request.method,
      pathname,
      query,
      headers,
      cookies: this.cookieJar,
      body
    }
    const match = findRoute(this.spec.routes, input)
    if (!match) return this.notFound()
    return this.execute(match.params, query, headers, body, match.route.handler)
  }

  private execute(
    params: Map<string, string>,
    query: Map<string, string>,
    headers: Map<string, string>,
    body: Map<string, string>,
    handler: HandlerOp[]
  ): VirtualResponse {
    const scope = new Map<string, unknown>([
      ['params', params],
      ['query', query],
      ['header', headers],
      ['cookie', this.cookieJar],
      ['body', body]
    ])
    const resolve = makeResolver(scope)
    const ctx: HandlerContext = {
      resolve,
      tables: this.tables,
      sessions: this.sessions,
      cookies: this.cookieJar,
      templates: this.templates,
      genId: this.idGenerator,
      itemResolver: row => makeItemResolver(resolve, row)
    }
    const pendingCookies: CookieDirective[] = []
    for (const op of handler) {
      const outcome = runOp(op, ctx)
      if (outcome.vars) this.applyVars(scope, outcome.vars)
      if (outcome.session) this.applySession(outcome.session)
      if (outcome.mutation) this.applyMutation(outcome.mutation)
      if (outcome.cookies) pendingCookies.push(...outcome.cookies)
      if (outcome.response) {
        this.applyCookies(pendingCookies)
        return outcome.response
      }
    }
    this.applyCookies(pendingCookies)
    return { status: 204, headers: { 'Content-Type': 'text/html' }, body: '' }
  }

  private applyVars(scope: Map<string, unknown>, vars: Array<[string, VarValue]>): void {
    for (const [key, value] of vars) scope.set(key, value)
  }

  private applyCookies(directives: CookieDirective[]): void {
    for (const directive of directives) {
      if (directive.value === null) this.cookieJar.delete(directive.name)
      else this.cookieJar.set(directive.name, directive.value)
    }
  }

  private applySession(directive: SessionDirective): void {
    if (directive.create) this.sessions.set(directive.create.id, directive.create.data)
    if (directive.destroyCookieValue) this.sessions.delete(directive.destroyCookieValue)
  }

  private applyMutation(mutation: MutationIntent): void {
    if (mutation.kind === 'insert' && mutation.row) {
      const rows = this.tables.get(mutation.table) ?? []
      rows.push(mutation.row)
      this.tables.set(mutation.table, rows)
      return
    }
    if (mutation.kind === 'update' && mutation.where && mutation.set) {
      const set = mutation.set
      for (const row of this.tables.get(mutation.table) ?? []) {
        if (rowMatches(row, mutation.where)) {
          for (const [field, value] of set) row.set(field, value)
        }
      }
      return
    }
    if (mutation.kind === 'delete' && mutation.where) {
      const where = mutation.where
      const kept = (this.tables.get(mutation.table) ?? []).filter(row => !rowMatches(row, where))
      this.tables.set(mutation.table, kept)
    }
  }

  private notFound(): VirtualResponse {
    const tpl = this.templates.get('not_found') ?? this.templates.get('404')
    const body = tpl ?? '<h1>404</h1><p>Pagina nao encontrada.</p>'
    return { status: 404, headers: { 'Content-Type': 'text/html' }, body }
  }
}
