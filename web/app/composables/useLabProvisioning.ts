import { ref, type Ref } from 'vue'
import { PROVISION_MESSAGES, type FetchSession, type LabSession } from './labSessionTypes'

interface ProvisioningDeps {
  session: Ref<LabSession | null>
  fetchSession: FetchSession
  onRunning: (s: LabSession) => void
  onFailed: (s: LabSession) => void
}

// Barra de progresso falsa + polling do provisionamento do container. Dominio
// proprio: sabe animar o progresso e consultar o status, mas delega o que fazer
// quando a sessao fica pronta/falha aos callbacks do orquestrador.
export function useLabProvisioning({ session, fetchSession, onRunning, onFailed }: ProvisioningDeps) {
  const provisionProgress = ref(0)
  const provisionMessage = ref<string>(PROVISION_MESSAGES[0] ?? '')
  let pollInterval: ReturnType<typeof setInterval> | null = null
  let fakeInterval: ReturnType<typeof setInterval> | null = null

  function clearFake(): void {
    if (!fakeInterval) return
    clearInterval(fakeInterval)
    fakeInterval = null
  }

  function clearPoll(): void {
    if (!pollInterval) return
    clearInterval(pollInterval)
    pollInterval = null
  }

  function stop(): void {
    clearFake()
    clearPoll()
  }

  function pollOnce(): Promise<void> {
    const id = session.value?.id
    if (!id) return Promise.resolve()
    return fetchSession(id)
      .then((data) => {
        const st = data.session.status
        if (st === 'running') onRunning(data.session)
        else if (st === 'failed' || st === 'terminated' || st === 'expired') onFailed(data.session)
      })
      .catch(() => { /* poll falho e retentado no proximo tick */ })
  }

  function start(): void {
    let step = 0
    clearFake()
    fakeInterval = setInterval(() => {
      step++
      provisionProgress.value = Math.min(step * 8, 90)
      const idx = Math.min(Math.floor(step / 3), PROVISION_MESSAGES.length - 1)
      provisionMessage.value = PROVISION_MESSAGES.at(idx) ?? ''
    }, 1000)
    clearPoll()
    pollInterval = setInterval(() => {
      void pollOnce()
    }, 3000)
  }

  function markReady(): void {
    provisionProgress.value = 100
    provisionMessage.value = 'Pronto!'
  }

  function reset(): void {
    provisionProgress.value = 0
    provisionMessage.value = PROVISION_MESSAGES[0] ?? ''
  }

  return { provisionProgress, provisionMessage, start, stop, markReady, reset }
}
