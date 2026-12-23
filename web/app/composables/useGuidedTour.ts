import { getCurrentInstance, isRef, onMounted, ref, computed, type Ref } from 'vue'

/**
 * Formato de um passo do tour guiado (vem de `front_matter.tutorial`, um array).
 *
 *   {
 *     target?: string             // seletor CSS do elemento a destacar. Sem target vira modal centralizado.
 *     title: string               // titulo do balao (texto puro, nunca HTML)
 *     body: string                // corpo do balao (texto puro, nunca HTML)
 *     placement?: 'top' | 'bottom' | 'left' | 'right'  // lado do balao em relacao ao alvo (padrao 'bottom')
 *   }
 *
 * ATENCAO: `target` vem de conteudo de aula - e tratado como dado (querySelector),
 * nunca injetado como HTML. `title`/`body` sao renderizados como texto, nao v-html.
 */
export interface GuidedTourStep {
  target?: string
  title: string
  body: string
  placement?: 'top' | 'bottom' | 'left' | 'right'
}

export function useGuidedTour(
  lessonHashid: string,
  steps: GuidedTourStep[] | Ref<GuidedTourStep[]>
) {
  const stepsRef = isRef(steps) ? steps : ref(steps)
  const key = `effront-tour-${lessonHashid}`

  const active = ref(false)
  const currentIndex = ref(0)
  const completed = ref(false)

  const total = computed(() => stepsRef.value.length)
  const currentStep = computed<GuidedTourStep | null>(() => stepsRef.value[currentIndex.value] ?? null)
  const isFirst = computed(() => currentIndex.value <= 0)
  const isLast = computed(() => currentIndex.value >= total.value - 1)

  function isDone(): boolean {
    try {
      return localStorage.getItem(key) === 'done'
    } catch {
      return false
    }
  }

  function persistDone(): void {
    try {
      localStorage.setItem(key, 'done')
    } catch {
      /* localStorage pode estar indisponivel */
    }
    // TODO(cross-device): persistir a conclusao em lesson_progress via API
    // (ex: PATCH /v1/lessons/<hashid>/tour_completed) quando o backend existir,
    // para o tour nao reabrir em outro dispositivo do mesmo usuario.
  }

  function start(): void {
    if (completed.value || total.value === 0 || isDone()) return
    currentIndex.value = 0
    active.value = true
  }

  function finish(): void {
    active.value = false
    completed.value = true
    persistDone()
  }

  function next(): void {
    if (isLast.value) {
      finish()
      return
    }
    currentIndex.value += 1
  }

  function prev(): void {
    if (isFirst.value) return
    currentIndex.value -= 1
  }

  function skip(): void {
    finish()
  }

  // Fora de um componente (ex: testes), onMounted vira no-op e emite aviso.
  if (getCurrentInstance()) {
    onMounted(() => {
      completed.value = isDone()
    })
  }

  return {
    active,
    currentIndex,
    currentStep,
    total,
    isFirst,
    isLast,
    completed,
    isDone,
    start,
    next,
    prev,
    skip,
    finish
  }
}
