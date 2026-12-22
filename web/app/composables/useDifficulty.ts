export interface DifficultyMeta {
  key: string
  label: string
  text: string
  bg: string
  border: string
  halo: string
  dot: string
  stars: number
  order: number
}

const FOUNDATIONAL: DifficultyMeta = {
  key: 'foundational',
  label: 'Introdutório',
  text: 'text-emerald-400',
  bg: 'bg-emerald-500/10',
  border: 'border-emerald-500/20',
  halo: 'rgba(16,185,129,0.30)',
  dot: '#10b981',
  stars: 1,
  order: 0
}

const EASY: DifficultyMeta = {
  key: 'easy',
  label: 'Fácil',
  text: 'text-emerald-400',
  bg: 'bg-emerald-500/10',
  border: 'border-emerald-500/20',
  halo: 'rgba(34,197,94,0.32)',
  dot: '#22c55e',
  stars: 2,
  order: 1
}

const MEDIUM: DifficultyMeta = {
  key: 'medium',
  label: 'Médio',
  text: 'text-orange-400',
  bg: 'bg-orange-500/10',
  border: 'border-orange-500/20',
  halo: 'rgba(249,115,22,0.32)',
  dot: '#f97316',
  stars: 3,
  order: 2
}

const HARD: DifficultyMeta = {
  key: 'hard',
  label: 'Difícil',
  text: 'text-red-400',
  bg: 'bg-red-500/10',
  border: 'border-red-500/20',
  halo: 'rgba(239,68,68,0.32)',
  dot: '#ef4444',
  stars: 4,
  order: 3
}

const MASTER: DifficultyMeta = {
  key: 'master',
  label: 'Mestre',
  text: 'text-purple-400',
  bg: 'bg-purple-500/10',
  border: 'border-purple-500/20',
  halo: 'rgba(168,85,247,0.38)',
  dot: '#a855f7',
  stars: 5,
  order: 4
}

const DIFFICULTY_LIST: DifficultyMeta[] = [FOUNDATIONAL, EASY, MEDIUM, HARD, MASTER]

const byKey = new Map<string, DifficultyMeta>(DIFFICULTY_LIST.map(d => [d.key, d]))

// Compatibilidade com os 3 níveis legados (beginner/intermediate/advanced)
const aliases = new Map<string, string>([
  ['beginner', 'easy'],
  ['intermediate', 'medium'],
  ['advanced', 'hard']
])

export function useDifficulty() {
  function difficultyMeta(difficulty: string | null | undefined): DifficultyMeta {
    const raw = difficulty ?? 'easy'
    const resolved = aliases.get(raw) ?? raw
    return byKey.get(resolved) ?? EASY
  }

  return { difficultyMeta, difficulties: DIFFICULTY_LIST }
}
