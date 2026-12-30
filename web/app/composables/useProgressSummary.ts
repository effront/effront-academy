import { ref, watch } from 'vue'
import type { ProgressPeriod, ProgressSummary } from '~/types/progress'

const STORAGE_KEY = 'ef:progress:period'
const VALID_PERIODS: readonly ProgressPeriod[] = ['week', 'month', 'total']

function isProgressPeriod(value: unknown): value is ProgressPeriod {
  return typeof value === 'string' && VALID_PERIODS.includes(value as ProgressPeriod)
}

function readStoredPeriod(): ProgressPeriod {
  if (!import.meta.client) {
    return 'week'
  }
  const stored = localStorage.getItem(STORAGE_KEY)
  return isProgressPeriod(stored) ? stored : 'week'
}

// Fonte de dados do painel /progresso: um unico GET /v1/progress/summary com o
// periodo selecionado. O periodo fica persistido em localStorage pra sobreviver a
// navegacoes e reloads.
export function useProgressSummary() {
  const period = ref<ProgressPeriod>(readStoredPeriod())

  watch(period, (value) => {
    if (import.meta.client) {
      localStorage.setItem(STORAGE_KEY, value)
    }
  })

  const { $api } = useApi()
  const getCachedData = usePayloadCache()

  // getCachedData reusa o payload ja carregado entre navegacoes (sem refetch); a
  // troca de periodo dispara refetch via watch: [period]. O clearNuxtData no
  // login/logout (useAuth) ja isola o cache por conta.
  const { data: summary, pending, error, refresh } = useAsyncData<ProgressSummary | null>(
    'progress-summary',
    () => $api<ProgressSummary>('/v1/progress/summary', { query: { period: period.value } }),
    { default: () => null, server: false, watch: [period], getCachedData }
  )

  return { summary, pending, error, period, refresh }
}
