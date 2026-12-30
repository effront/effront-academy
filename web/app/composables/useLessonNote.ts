import { computed, ref, watch } from 'vue'
import type { Note, NoteUpsert } from '~/types/note'
import { usePayloadCache } from '~/composables/usePayloadCache'

export type NoteSaveStatus = 'idle' | 'saving' | 'saved' | 'error'

const SAVE_DEBOUNCE_MS = 800

// Gerencia a nota (kind=lesson_note) de uma aula: carrega do backend, expoe o
// markdown cru editavel e persiste com autosave debounced. O isolamento por
// conta vem do clearNuxtData() no login/logout (useAuth).
export function useLessonNote(lessonHashid: string) {
  const { $api } = useApi()
  const payloadCache = usePayloadCache()

  const bodyRaw = ref('')
  const status = ref<NoteSaveStatus>('idle')
  const loaded = ref(false)

  const { data: note, status: fetchStatus } = useAsyncData<Note | null>(
    `lesson-note-${lessonHashid}`,
    () => $api<Note | null>(`/v1/lessons/${lessonHashid}/note`).catch(() => null),
    { server: false, getCachedData: payloadCache }
  )

  // Sincroniza o editor so quando o fetch conclui (sucesso ou erro), evitando
  // disparar um autosave do estado vazio inicial.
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
    $api<Note>(`/v1/lessons/${lessonHashid}/note`, { method: 'PUT', body: payload })
      .then((saved) => {
        note.value = saved
        status.value = 'saved'
      })
      .catch(() => {
        status.value = 'error'
      })
  }

  function save() {
    if (timer) clearTimeout(timer)
    persist()
  }

  watch(bodyRaw, () => {
    if (!loaded.value) return
    if (timer) clearTimeout(timer)
    timer = setTimeout(persist, SAVE_DEBOUNCE_MS)
  })

  const isSaving = computed(() => status.value === 'saving')

  return { note, bodyRaw, status, isSaving, loaded, save }
}
