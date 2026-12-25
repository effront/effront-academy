import type { Ref } from 'vue'
import type { FetchSession, LabSession } from './labSessionTypes'

interface LivenessDeps {
  session: Ref<LabSession | null>
  fetchSession: FetchSession
  onDead: (status: LabSession['status']) => void
  isStopping: () => boolean
}

// Checagem periodica de que a sessao ainda esta viva no servidor (encerrada,
// expirada, falhou ou sumiu), para a UI nao ficar pendurada em "rodando". Delega
// a transicao para a tela de fim ao callback onDead do orquestrador.
export function useLabLiveness({ session, fetchSession, onDead, isStopping }: LivenessDeps) {
  let liveInterval: ReturnType<typeof setInterval> | null = null

  function clearLiveness(): void {
    if (!liveInterval) return
    clearInterval(liveInterval)
    liveInterval = null
  }

  function revalidate(): Promise<void> {
    const id = session.value?.id
    if (!id || isStopping()) return Promise.resolve()
    return fetchSession(id)
      .then((data) => {
        if (data.session.status === 'running') {
          session.value = data.session
          return
        }
        onDead(data.session.status)
      })
      .catch((e: unknown) => {
        const err = e as { status?: number, statusCode?: number }
        if (err.status === 404 || err.statusCode === 404) onDead('terminated')
        // outros erros (rede momentanea) sao ignorados e retentados no proximo tick
      })
  }

  function startLiveness(): void {
    clearLiveness()
    liveInterval = setInterval(() => {
      void revalidate()
    }, 25000)
  }

  return { revalidate, startLiveness, clearLiveness }
}
