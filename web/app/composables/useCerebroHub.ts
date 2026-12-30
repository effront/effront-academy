import { ref } from 'vue'
import type { Note } from '~/types/note'
import type { GraphLessonSelection } from '~/types/graph'

// Orquestra o detalhe aberto no hub /cerebro: ou uma aula, ou uma nota (nunca os
// dois ao mesmo tempo). Aula abre um painel de detalhe no drawer com botao de ir
// ate ela; qualquer nota (daily/permanent/lesson_note) abre o editor no proprio
// drawer, sem tirar o usuario do grafo. Mantem o <script> da pagina enxuto.
export function useCerebroHub() {
  const { $api } = useApi()

  const selected = ref<Note | null>(null)
  const selectedLesson = ref<GraphLessonSelection | null>(null)
  const loadingNote = ref(false)

  function closeNote() {
    selected.value = null
  }

  function closeLesson() {
    selectedLesson.value = null
  }

  // Aula selecionada no grafo: abre o detalhe no drawer (fecha nota aberta).
  function selectLesson(lesson: GraphLessonSelection) {
    selected.value = null
    selectedLesson.value = lesson
  }

  // Qualquer nota abre o detalhe no drawer (fecha aula aberta), sem navegar.
  function openNote(note: Note) {
    selectedLesson.value = null
    selected.value = note
  }

  // Grafo e backlinks entregam so o hashid: carrega a nota e aplica a mesma regra.
  function openByHashid(hashid: string) {
    loadingNote.value = true
    $api<Note>(`/v1/notes/${hashid}`)
      .then((note) => { openNote(note) })
      .catch(() => { /* nota pode ter sido removida ou arquivada */ })
      .finally(() => { loadingNote.value = false })
  }

  return { selected, selectedLesson, loadingNote, closeNote, closeLesson, selectLesson, openNote, openByHashid }
}
