// Interpolacao de template `{{var}}` (escapada) e `{{{var}}}` (HTML cru, so
// para fragmentos ja produzidos e escapados pelo proprio motor). Sem logica:
// nada de condicionais ou loops aqui - a iteracao sobre listas vive no handler
// render/respond, que chama este modulo por item.
//
// Os padroes usam classe de caractere simples [\w.] e quantificador unico, sem
// aninhamento, para evitar ReDoS.

const TRIPLE = /\{\{\{\s*([\w.]+)\s*\}\}\}/g
const DOUBLE = /\{\{\s*([\w.]+)\s*\}\}/g

// O resolvedor pode devolver tipos nao-serializaveis (Map de linha, lista de
// linhas); so valores escalares viram texto, o resto vira string vazia.
export type RefResolver = (ref: string) => unknown

export function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
}

function stringify(value: unknown): string {
  if (value === undefined || value === null) return ''
  if (typeof value === 'string') return value
  if (typeof value === 'number' || typeof value === 'boolean') return String(value)
  return ''
}

// Interpola um template. Primeiro resolve o cru (triplo), depois o escapado,
// para que marcadores dentro de valores crus ja inseridos nao sejam
// reprocessados.
export function interpolate(template: string, resolve: RefResolver): string {
  const withRaw = template.replace(TRIPLE, (_m, ref: string) => stringify(resolve(ref)))
  return withRaw.replace(DOUBLE, (_m, ref: string) => escapeHtml(stringify(resolve(ref))))
}
