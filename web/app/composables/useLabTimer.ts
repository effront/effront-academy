import { computed, ref, type Ref } from 'vue'
import type { LabSession } from './labSessionTypes'

// Contagem regressiva da sessao de lab: deriva os segundos restantes do expires_at
// e expoe display e cor. Dominio proprio, sem dependencia de rede ou provisionamento.
export function useLabTimer(session: Ref<LabSession | null>) {
  const remainingSeconds = ref(0)
  let timerInterval: ReturnType<typeof setInterval> | null = null

  function clearTimer(): void {
    if (!timerInterval) return
    clearInterval(timerInterval)
    timerInterval = null
  }

  function updateRemaining(): void {
    const expires = session.value?.expires_at
    if (!expires) return
    const diff = Math.max(0, Math.floor((new Date(expires).getTime() - Date.now()) / 1000))
    remainingSeconds.value = diff
    if (diff <= 0) {
      if (session.value) session.value.status = 'expired'
      clearTimer()
    }
  }

  function startTimer(): void {
    if (!session.value?.expires_at) return
    updateRemaining()
    clearTimer()
    timerInterval = setInterval(updateRemaining, 1000)
  }

  const timerDisplay = computed(() => {
    const m = Math.floor(remainingSeconds.value / 60)
    const s = remainingSeconds.value % 60
    return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
  })

  const timerColor = computed(() => {
    if (remainingSeconds.value <= 60) return 'text-red-400'
    if (remainingSeconds.value <= 300) return 'text-orange-400'
    return 'text-white/60'
  })

  return { remainingSeconds, timerDisplay, timerColor, startTimer, clearTimer, updateRemaining }
}
