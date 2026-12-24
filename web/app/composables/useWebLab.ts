import { VirtualServer } from '~/lib/weblab/engine'
import { loadWebLabSpec } from '~/lib/weblab/loadWebLabSpec'
import { completedObjectiveIds } from '~/lib/weblab/objectives'
import type { OobHit, TranscriptEntry, VirtualRequest, VirtualResponse, WebLabSpec } from '~/lib/weblab/types'

// Estado do WebLab no cliente. Mesmo shape de useRoomTasks/useChallenges
// (nunca Pinia). O motor (VirtualServer) e sincrono e deterministico; aqui so
// guardamos refs e orquestramos navegacao/replay/reset + o historico do proxy.
export function useWebLab(slug: string) {
  const spec = shallowRef<WebLabSpec | null>(null)
  const server = shallowRef<VirtualServer | null>(null)
  const history = ref<TranscriptEntry[]>([])
  const currentResponse = shallowRef<VirtualResponse | null>(null)
  const currentPath = ref('')
  const loading = ref(true)
  const error = ref<string | null>(null)
  // Collaborator OOB: dominio da sessao + hits recebidos (SSRF/vulns cegas).
  const collaboratorDomain = ref('')
  const collaboratorHits = ref<OobHit[]>([])
  let seq = 0

  function syncOob() {
    const srv = server.value
    collaboratorHits.value = srv ? [...srv.oobLog] : []
  }

  function record(method: string, path: string, body: Record<string, string> | undefined, res: VirtualResponse) {
    const entry: TranscriptEntry = {
      id: `req-${++seq}`,
      method,
      path,
      status: res.status,
      request_body: body,
      response_headers: res.headers,
      response_body: res.body,
      timestamp: Date.now()
    }
    history.value = [...history.value, entry]
  }

  // Envia uma requisicao pelo motor e registra no historico, devolvendo a
  // resposta. Nao mexe na view do navegador - e o que o Repeater usa para
  // reenviar sem sair da pagina atual.
  function send(req: VirtualRequest): VirtualResponse | null {
    const srv = server.value
    if (!srv) return null
    const res = srv.handle(req)
    record(req.method, req.path, req.body, res)
    syncOob()
    return res
  }

  function navigate(method: string, path: string, body?: Record<string, string>) {
    const res = send({ method, path, body })
    if (!res) return
    currentResponse.value = res
    currentPath.value = path
  }

  function replay(entry: TranscriptEntry) {
    navigate(entry.method, entry.path, entry.request_body)
  }

  function reset() {
    const srv = server.value
    const loaded = spec.value
    if (!srv || !loaded) return
    srv.reset()
    history.value = []
    syncOob()
    navigate('GET', loaded.site.entry_path)
  }

  function init(): Promise<void> {
    loading.value = true
    error.value = null
    const token = `c${crypto.randomUUID().replace(/-/g, '').slice(0, 5)}`
    return loadWebLabSpec(slug)
      .then((loaded) => {
        spec.value = loaded
        const srv = new VirtualServer(loaded, { collaboratorToken: token })
        server.value = srv
        collaboratorDomain.value = srv.collaborator
        navigate('GET', loaded.site.entry_path)
      })
      .catch((e: unknown) => {
        error.value = e instanceof Error ? e.message : 'Falha ao carregar o WebLab'
      })
      .finally(() => {
        loading.value = false
      })
  }

  const hostname = computed(() => spec.value?.site.hostname ?? '')
  const title = computed(() => spec.value?.site.title ?? '')
  // Objetivos concluidos: derivado do historico (toda requisicao feita pelo
  // navegador/proxy entra em history), reavaliado a cada nova entrada.
  const completedObjectives = computed<Set<string>>(() =>
    completedObjectiveIds(spec.value?.objectives ?? [], history.value)
  )

  return {
    spec,
    server,
    history,
    currentResponse,
    currentPath,
    loading,
    error,
    hostname,
    title,
    completedObjectives,
    collaboratorDomain,
    collaboratorHits,
    init,
    navigate,
    send,
    replay,
    reset
  }
}
