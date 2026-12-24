// Fuzzer de rotas do WebLab, no estilo do ZatchBuster da Effront (web content
// discovery). Aqui NAO roda o binario Zig: isto e so a logica pura (classificar
// status, normalizar path, wordlist padrao) que o app Vue usa para disparar a
// wordlist contra o motor em memoria via a funcao send. Vive em lib/weblab e por
// isso e varrido pelo guard anti-execucao (noExec): nada de eval/Function.

export type FuzzClass = 'found' | 'redirect' | 'forbidden' | 'error' | 'miss'

export interface FuzzResult {
  word: string
  path: string
  status: number
  klass: FuzzClass
  size: number
}

// Classifica o status HTTP em categorias uteis para recon. 404 e "miss"
// (nada ali); 2xx achou; 3xx redireciona; 401/403 existe mas e protegido
// (pista forte); 5xx estourou (a rota existe e quebrou).
export function classifyStatus(status: number): FuzzClass {
  if (status === 404) return 'miss'
  if (status >= 200 && status < 300) return 'found'
  if (status >= 300 && status < 400) return 'redirect'
  if (status === 401 || status === 403) return 'forbidden'
  if (status >= 500) return 'error'
  return 'miss'
}

// Monta o path absoluto juntando o prefixo com a palavra da wordlist, sem barra
// dupla e sempre comecando em "/".
export function fuzzPath(prefix: string, word: string): string {
  const base = (prefix || '/').trim()
  const clean = word.trim().replace(/^\/+/, '')
  const sep = base.endsWith('/') ? '' : '/'
  const full = `${base}${sep}${clean}`
  return full.startsWith('/') ? full : `/${full}`
}

// Le a wordlist editavel: uma palavra por linha, ignora linhas em branco e
// comentarios (#), remove duplicatas preservando a ordem.
export function parseWordlist(text: string): string[] {
  const seen = new Set<string>()
  const words: string[] = []
  for (const raw of text.split('\n')) {
    const line = raw.trim()
    if (!line || line.startsWith('#')) continue
    if (seen.has(line)) continue
    seen.add(line)
    words.push(line)
  }
  return words
}

// Wordlist padrao enxuta, com os caminhos mais comuns de recon web.
export const DEFAULT_WORDLIST: string[] = [
  'admin', 'login', 'logout', 'dashboard', 'painel', 'home', 'index',
  'docs', 'doc', 'api', 'files', 'download', 'uploads', 'upload',
  'backup', 'config', 'settings', 'users', 'user', 'account', 'perfil',
  'orders', 'pedidos', 'search', 'busca', 'internal', 'interno', 'private',
  'status', 'health', 'importar', 'import', 'debug', 'test', 'dev', 'old',
  'robots.txt', 'sitemap.xml', '.env', '.git', '.git/config'
]
