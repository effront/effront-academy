// Diff de texto por linha (LCS) para o Comparer do proxy didatico. Puro e
// deterministico, sem dependencia de DOM nem execucao dinamica. Vive em
// lib/weblab e por isso e varrido pelo guard anti-execucao (noExec).

export type DiffKind = 'same' | 'add' | 'remove'

export interface DiffLine {
  kind: DiffKind
  text: string
}

// Tabela LCS classica (programacao dinamica). Indices numericos em Array, nunca
// acesso por chave string dinamica.
function lcsTable(a: string[], b: string[]): number[][] {
  const rows = a.length + 1
  const cols = b.length + 1
  const table: number[][] = Array.from({ length: rows }, () => new Array<number>(cols).fill(0))
  for (let i = a.length - 1; i >= 0; i--) {
    const rowNext = table[i + 1] ?? []
    const row = table[i] ?? []
    for (let j = b.length - 1; j >= 0; j--) {
      const diagonal = rowNext[j + 1] ?? 0
      const down = rowNext[j] ?? 0
      const right = row[j + 1] ?? 0
      row[j] = a[i] === b[j] ? diagonal + 1 : Math.max(down, right)
    }
  }
  return table
}

export function diffLines(before: string, after: string): DiffLine[] {
  const a = before.split('\n')
  const b = after.split('\n')
  const table = lcsTable(a, b)
  const out: DiffLine[] = []
  let i = 0
  let j = 0
  while (i < a.length && j < b.length) {
    if (a[i] === b[j]) {
      out.push({ kind: 'same', text: a[i] ?? '' })
      i++
      j++
      continue
    }
    const down = table[i + 1]?.[j] ?? 0
    const right = table[i]?.[j + 1] ?? 0
    if (down >= right) {
      out.push({ kind: 'remove', text: a[i] ?? '' })
      i++
    } else {
      out.push({ kind: 'add', text: b[j] ?? '' })
      j++
    }
  }
  while (i < a.length) out.push({ kind: 'remove', text: a[i++] ?? '' })
  while (j < b.length) out.push({ kind: 'add', text: b[j++] ?? '' })
  return out
}

// Resumo rapido para rotular o diff (ex: "3 adicionadas, 1 removida").
export function diffSummary(lines: DiffLine[]): { added: number, removed: number, same: number } {
  let added = 0
  let removed = 0
  let same = 0
  for (const line of lines) {
    if (line.kind === 'add') added++
    else if (line.kind === 'remove') removed++
    else same++
  }
  return { added, removed, same }
}
