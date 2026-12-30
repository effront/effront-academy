import type { NoteKind } from '~/types/note'

export interface NoteKindMeta {
  icon: string
  label: string
}

// Icone e rotulo por tipo de nota. Switch (nao acesso por indice) pra passar
// no Codacy e cobrir todos os kinds de forma exaustiva.
export function noteKindMeta(kind: NoteKind): NoteKindMeta {
  switch (kind) {
    case 'lesson_note':
      return { icon: 'i-lucide-graduation-cap', label: 'aula' }
    case 'daily':
      return { icon: 'i-lucide-calendar-days', label: 'diário' }
    case 'permanent':
      return { icon: 'i-lucide-sparkles', label: 'nota' }
  }
}

export function useNoteMeta() {
  return { noteKindMeta }
}
