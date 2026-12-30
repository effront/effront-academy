import { computed, ref, shallowRef } from 'vue'
import type { ComputedRef, Ref } from 'vue'
import type { Note, NoteKind } from '~/types/note'
import { usePayloadCache } from '~/composables/usePayloadCache'

export interface NotesFilter {
  kind?: NoteKind
  tag?: string
  q?: string
  archived?: boolean
}

export interface NoteCreate {
  kind: NoteKind
  body_raw: string
  title?: string | null
  tags?: string[]
}

export interface NoteExportParams {
  kind?: NoteKind
  year?: number
}

type FilterSource = Ref<NotesFilter> | ComputedRef<NotesFilter> | (() => NotesFilter)

function resolveFilter(source?: FilterSource): NotesFilter {
  if (typeof source === 'function') return source()
  return source?.value ?? {}
}

// Monta a query string de listagem sem acesso dinamico por indice (Codacy).
function buildListQuery(filter: NotesFilter): Record<string, string> {
  const query: Record<string, string> = {}
  if (filter.kind) query.kind = filter.kind
  if (filter.tag) query.tag = filter.tag
  if (filter.q) query.q = filter.q
  if (filter.archived) query.archived = 'true'
  return query
}

function buildExportQuery(params: NoteExportParams): Record<string, string> {
  const query: Record<string, string> = {}
  if (params.kind) query.kind = params.kind
  if (params.year) query.year = String(params.year)
  return query
}

// CRUD e listagem filtrada das notas do segundo cerebro. A listagem reage aos
// filtros (kind/tag/q/archived) via watch; o getCachedData reusa o payload entre
// navegacoes e o clearNuxtData (useAuth) isola por conta. keyPrefix separa listas
// distintas (ex.: browser geral vs diario) pra nao colidirem no cache.
export function useNotes(filters?: FilterSource, keyPrefix = 'notes') {
  const { $api } = useApi()

  // Os recursos genericos /v1/notes usam o wrapper "note:" (params.expect no
  // backend); so os endpoints de conveniencia (daily, nota de aula) recebem o
  // corpo no nivel raiz.
  function create(payload: NoteCreate) {
    return $api<Note>('/v1/notes', { method: 'POST', body: { note: payload } })
  }

  function update(hashid: string, payload: Partial<NoteCreate>) {
    return $api<Note>(`/v1/notes/${hashid}`, { method: 'PATCH', body: { note: payload } })
  }

  function destroy(hashid: string) {
    return $api<unknown>(`/v1/notes/${hashid}`, { method: 'DELETE' })
  }

  function archive(hashid: string) {
    return $api<Note>(`/v1/notes/${hashid}/archive`, { method: 'PATCH' })
  }

  function unarchive(hashid: string) {
    return $api<Note>(`/v1/notes/${hashid}/unarchive`, { method: 'PATCH' })
  }

  function exportMarkdown(params: NoteExportParams = {}) {
    return $api<string>('/v1/notes/export', { query: buildExportQuery(params) })
  }

  const mutations = { create, update, destroy, archive, unarchive, exportMarkdown }

  // Sem filtro: consumidor so quer mutacoes (ex.: destilacao). Evita um GET
  // /v1/notes desnecessario e devolve uma lista vazia estavel.
  if (!filters) {
    const empty = ref<Note[]>([])
    const idle = ref(false)
    const noError = shallowRef<Error | null>(null)
    return { notes: empty, pending: idle, error: noError, refresh: () => Promise.resolve(), ...mutations }
  }

  const getCachedData = usePayloadCache()
  const activeFilter = computed<NotesFilter>(() => resolveFilter(filters))

  const { data: notes, pending, error, refresh } = useAsyncData<Note[]>(
    keyPrefix,
    () => $api<Note[]>('/v1/notes', { query: buildListQuery(activeFilter.value) }),
    { default: () => [], server: false, watch: [activeFilter], getCachedData }
  )

  return { notes, pending, error, refresh, ...mutations }
}
