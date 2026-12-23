import { readdirSync, readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { describe, expect, it } from 'vitest'

// Guard anti-execucao: o motor do WebLab jamais pode avaliar codigo. Este teste
// falha se qualquer padrao de execucao dinamica aparecer nos fontes de
// lib/weblab (excluindo os proprios testes).

const here = dirname(fileURLToPath(import.meta.url))
const libRoot = join(here, '..')

const FORBIDDEN: Array<{ label: string, pattern: RegExp }> = [
  { label: 'eval(', pattern: /\beval\s*\(/ },
  { label: 'new Function', pattern: /\bnew\s+Function\s*\(/ },
  { label: 'Function(', pattern: /\bFunction\s*\(/ },
  { label: 'import(', pattern: /\bimport\s*\(/ }
]

function collectSources(dir: string): string[] {
  const files: string[] = []
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === '__tests__') continue
    const full = join(dir, entry.name)
    if (entry.isDirectory()) {
      files.push(...collectSources(full))
    } else if (entry.name.endsWith('.ts')) {
      files.push(full)
    }
  }
  return files
}

describe('guard anti-execucao em lib/weblab', () => {
  const sources = collectSources(libRoot)

  it('encontra os fontes do motor', () => {
    expect(sources.length).toBeGreaterThan(0)
  })

  it('nenhum fonte usa eval/Function/import()', () => {
    const offenders: string[] = []
    for (const file of sources) {
      const content = readFileSync(file, 'utf8')
      for (const { label, pattern } of FORBIDDEN) {
        if (pattern.test(content)) offenders.push(`${file}: ${label}`)
      }
    }
    expect(offenders).toEqual([])
  })
})
