// Helpers do Repeater/Comparer do proxy didatico. Puro e testavel: conversao
// entre o corpo de uma requisicao (Record<string,string>) e a edicao em texto
// (uma linha chave=valor por campo, estilo proxy). Vive em lib/weblab e por
// isso e varrido pelo guard anti-execucao (noExec).

import type { TranscriptEntry, VirtualRequest } from './types'

// Serializa o corpo para edicao: uma linha `chave=valor` por campo.
export function formatBody(body: Record<string, string> | undefined): string {
  if (!body) return ''
  return Object.entries(body).map(([key, value]) => `${key}=${value}`).join('\n')
}

// Faz o caminho inverso. Usa Object.fromEntries (nunca atribuicao por colchete,
// que o Codacy marca como injection sink). Linhas em branco sao ignoradas.
export function parseBody(text: string): Record<string, string> | undefined {
  const trimmed = text.trim()
  if (!trimmed) return undefined
  const pairs: Array<[string, string]> = []
  for (const line of trimmed.split('\n')) {
    if (!line.trim()) continue
    const eq = line.indexOf('=')
    const key = eq === -1 ? line.trim() : line.slice(0, eq).trim()
    const value = eq === -1 ? '' : line.slice(eq + 1)
    if (key) pairs.push([key, value])
  }
  return pairs.length ? Object.fromEntries(pairs) : undefined
}

// Monta a requisicao editavel a partir de uma entrada do historico (ou de um
// estado em branco quando nao ha semente).
export interface DraftRequest {
  method: string
  path: string
  bodyText: string
}

export function draftFromEntry(entry: TranscriptEntry | null): DraftRequest {
  if (!entry) return { method: 'GET', path: '/', bodyText: '' }
  return {
    method: entry.method,
    path: entry.path,
    bodyText: formatBody(entry.request_body)
  }
}

export function draftFromRequest(req: VirtualRequest | null): DraftRequest {
  if (!req) return { method: 'GET', path: '/', bodyText: '' }
  return {
    method: req.method,
    path: req.path,
    bodyText: formatBody(req.body)
  }
}

const HTTP_METHODS = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'HEAD', 'OPTIONS']

// Separa metodo e path, tolerando o aluno colar a "request line" inteira no
// campo de path (ex: "GET /docs/x" ou "GET /docs/x HTTP/1.1"). Nesse caso o
// metodo embutido vence o do seletor. Sempre devolve um path comecando em "/".
export function splitMethodPath(method: string, path: string): { method: string, path: string } {
  let verb = method.trim().toUpperCase() || 'GET'
  let rest = path.trim() || '/'
  const match = /^([A-Za-z]+)\s+(\/\S*)/.exec(rest)
  if (match) {
    const embedded = (match[1] ?? '').toUpperCase()
    const embeddedPath = match[2] ?? ''
    if (HTTP_METHODS.includes(embedded) && embeddedPath) {
      verb = embedded
      rest = embeddedPath
    }
  }
  if (!rest.startsWith('/')) rest = `/${rest}`
  return { method: verb, path: rest }
}

export function draftToRequest(draft: DraftRequest): VirtualRequest {
  const { method, path } = splitMethodPath(draft.method, draft.path)
  const body = parseBody(draft.bodyText)
  return body ? { method, path, body } : { method, path }
}

// Representa a resposta como um "raw HTTP" legivel no proxy (status + headers +
// corpo). Mostrado sempre como texto escapado, nunca renderizado como HTML.
export function formatRawResponse(status: number, headers: Record<string, string>, body: string): string {
  const head = Object.entries(headers).map(([key, value]) => `${key}: ${value}`).join('\n')
  return `HTTP ${status}\n${head}\n\n${body}`
}

// Monta a request line + Host (+ corpo form-urlencoded) de uma requisicao para
// exibicao no proxy. So texto: o envio real continua passando method/path/body
// pelo motor.
export function formatRawRequest(
  method: string,
  path: string,
  host: string,
  body?: Record<string, string>
): string {
  const lines = [`${method} ${path} HTTP/1.1`, `Host: ${host || 'lab.local'}`]
  if (body) {
    const raw = Object.entries(body).map(([key, value]) => `${key}=${value}`).join('&')
    if (raw) {
      lines.push('Content-Type: application/x-www-form-urlencoded')
      return `${lines.join('\n')}\n\n${raw}`
    }
  }
  return lines.join('\n')
}
