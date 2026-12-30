// Contrato das notas do "segundo cerebro".
// Fonte da verdade: api (model Note + NoteBlueprint). Mudou o payload? Atualize aqui.

export type NoteKind = 'lesson_note' | 'daily' | 'permanent'

export interface Note {
  hashid: string
  kind: NoteKind
  lesson_hashid: string | null
  note_date: string | null // YYYY-MM-DD, so quando kind = 'daily'
  title: string | null
  body_raw: string // markdown cru (o que o editor edita)
  body_html: string // html ja sanitizado no servidor (para preview/leitura)
  tags: string[]
  archived_at: string | null // ISO8601 quando arquivada; null quando ativa
  created_at: string
  updated_at: string
}

// Payload de upsert da nota de uma aula: PUT /v1/lessons/:hashid/note
export interface NoteUpsert {
  body_raw: string
  title?: string | null
}

// Backlink: nota-fonte que aponta (via [[...]]) para o alvo consultado (nota ou aula).
// Fonte: GET /v1/notes/:hashid/backlinks e GET /v1/lessons/:hashid/backlinks.
export interface Backlink {
  note_hashid: string
  title: string
  kind: NoteKind
  lesson_hashid: string | null
}

// Item do autocomplete de wikilink (nota ou aula). Fonte: GET /v1/notes/suggest.
export interface WikilinkSuggestion {
  hashid: string
  title: string
  kind?: NoteKind
  slug?: string
}

export interface SuggestResponse {
  notes: { hashid: string, title: string, kind: NoteKind }[]
  lessons: { hashid: string, title: string, slug: string }[]
}
