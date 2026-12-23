// Casamento de rota: metodo + path com `:param` + matchers opcionais
// (query/header/cookie/body). Primeiro-match vence. Sem regex: o path e casado
// por split de segmentos, eliminando qualquer risco de ReDoS.

import type { HttpMethod, RouteMatchers, WebLabRoute } from './types'

export interface MatchInput {
  method: string
  pathname: string
  query: ReadonlyMap<string, string>
  headers: ReadonlyMap<string, string>
  cookies: ReadonlyMap<string, string>
  body: ReadonlyMap<string, string>
}

export interface RouteMatch {
  route: WebLabRoute
  params: Map<string, string>
}

function methodMatches(routeMethod: HttpMethod | HttpMethod[], method: string): boolean {
  const upper = method.toUpperCase()
  if (Array.isArray(routeMethod)) return routeMethod.some(m => m.toUpperCase() === upper)
  return routeMethod.toUpperCase() === upper
}

function splitSegments(path: string): string[] {
  return path.split('/').filter(segment => segment.length > 0)
}

// Retorna os params capturados se o pattern casa o pathname, senao null.
export function matchPath(pattern: string, pathname: string): Map<string, string> | null {
  const patternSegments = splitSegments(pattern)
  const pathSegments = splitSegments(pathname)
  if (patternSegments.length !== pathSegments.length) return null

  const params = new Map<string, string>()
  for (let i = 0; i < patternSegments.length; i++) {
    const patternSegment = patternSegments[i] ?? ''
    const pathSegment = pathSegments[i] ?? ''
    if (patternSegment.startsWith(':')) {
      params.set(patternSegment.slice(1), safeDecode(pathSegment))
    } else if (patternSegment !== pathSegment) {
      return null
    }
  }
  return params
}

function safeDecode(value: string): string {
  try {
    return decodeURIComponent(value)
  } catch {
    return value
  }
}

function groupMatches(expected: Record<string, string> | undefined, actual: ReadonlyMap<string, string>): boolean {
  if (!expected) return true
  for (const [key, value] of Object.entries(expected)) {
    if (actual.get(key) !== value) return false
  }
  return true
}

function matchersPass(matchers: RouteMatchers | undefined, input: MatchInput): boolean {
  if (!matchers) return true
  return groupMatches(matchers.query, input.query)
    && groupMatches(matchers.header, input.headers)
    && groupMatches(matchers.cookie, input.cookies)
    && groupMatches(matchers.body, input.body)
}

export function findRoute(routes: WebLabRoute[], input: MatchInput): RouteMatch | null {
  for (const route of routes) {
    if (!methodMatches(route.method, input.method)) continue
    const params = matchPath(route.path, input.pathname)
    if (!params) continue
    if (!matchersPass(route.match, input)) continue
    return { route, params }
  }
  return null
}
