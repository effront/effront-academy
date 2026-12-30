import { computed, ref, watch } from 'vue'
import type { Note, NoteUpsert } from '~/types/note'
import { usePayloadCache } from '~/composables/usePayloadCache'

export type DailySaveStatus = 'idle' | 'saving' | 'saved' | 'error'

const SAVE_DEBOUNCE_MS = 800

export function todayIso(): string {
  const now = new Date()
  const month = String(now.getMonth() + 1).padStart(2, '0')
  const day = String(now.getDate()).padStart(2, '0')
  return `${now.getFullYear()}-${month}-${day}`
}

// Soma dias a uma data YYYY-MM-DD sem fuso (UTC) e devolve YYYY-MM-DD.
function shiftDate(iso: string, delta: number): string {
  const base = new Date(`${iso}T00:00:00Z`)
  base.setUTCDate(base.getUTCDate() + delta)
  return base.toISOString().slice(0, 10)
}

// Diario (kind=daily): edita a nota do dia selecionado com autosave debounced,
// navega entre datas e lista as dailies em ordem cronologica. Espelha o padrao do
// useLessonNote; isolamento por conta vem do clearNuxtData (useAuth).
export function useDaily(initialDate?: string) {
  const { $api } = useApi()
  const getCachedData = usePayloadCache()

  const date = ref(initialDate ?? todayIso())
  const bodyRaw = ref('')
  const status = ref<DailySaveStatus>('idle')
  const loaded = ref(false)

  const { data: note, status: fetchStatus } = useAsyncData<Note | null>(
    'daily-note',
    () => $api<Note | null>('/v1/notes/daily', { query: { date: date.value } }).catch(() => null),
    { default: () => null, server: false, watch: [date], getCachedData }
  )

  const { data: dailies, refresh: refreshList } = useAsyncData<Note[]>(
    'daily-list',
    () => $api<Note[]>('/v1/notes', { query: { kind: 'daily' } }),
    { default: () => [], server: false, getCachedData }
  )

  watch(date, () => {
    loaded.value = false
  })

  watch(fetchStatus, (value) => {
    if (value !== 'success' && value !== 'error') return
    if (loaded.value) return
    bodyRaw.value = note.value?.body_raw ?? ''
    loaded.value = true
  }, { immediate: true })

  let timer: ReturnType<typeof setTimeout> | null = null

  function persist() {
    const payload: NoteUpsert = { body_raw: bodyRaw.value }
    status.value = 'saving'
    $api<Note>('/v1/notes/daily', { method: 'PUT', query: { date: date.value }, body: payload })
      .then((saved) => {
        note.value = saved
        status.value = 'saved'
        return refreshList()
      })
      .catch(() => { status.value = 'error' })
  }

  watch(bodyRaw, () => {
    if (!loaded.value) return
    if (bodyRaw.value === (note.value?.body_raw ?? '')) return
    if (timer) clearTimeout(timer)
    timer = setTimeout(persist, SAVE_DEBOUNCE_MS)
  })

  function goToDate(value: string) {
    date.value = value
  }
  function prevDay() {
    date.value = shiftDate(date.value, -1)
  }
  function nextDay() {
    date.value = shiftDate(date.value, 1)
  }
  function goToday() {
    date.value = todayIso()
  }

  const isToday = computed(() => date.value === todayIso())
  const canGoNext = computed(() => date.value < todayIso())

  return {
    date, bodyRaw, status, note, dailies, isToday, canGoNext,
    goToDate, prevDay, nextDay, goToday
  }
}
