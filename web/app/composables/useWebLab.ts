import { computed, ref, shallowRef, watch } from 'vue'
import { reloadNuxtApp } from '#app'
import { VirtualServer } from '~/lib/weblab/engine'
import { loadWebLabSpec } from '~/lib/weblab/loadWebLabSpec'
import { completedObjectiveIds } from '~/lib/weblab/objectives'
import { useProxyTools } from '~/composables/useProxyTools'
import type { OobHit, TranscriptEntry, VirtualRequest, VirtualResponse, WebLabSpec } from '~/lib/weblab/types'

// Um cliente com bundle antigo (logo apos um deploy) pode nao ter o fixture novo
// no registry, e loadWebLabSpec rejeita com "spec nao encontrado". Nesse caso
// recarregamos a app UMA vez para buscar os assets atualizados; o guard em
// sessionStorage (por slug) evita loop se o spec realmente nao existir.
function reloadIfStaleSpec(slug: string): boolean {
  if (!import.meta.client) return false
  const key = `weblab-stale-reload:${slug}`
  if (sessionStorage.getItem(key)) return false
  sessionStorage.setItem(key, '1')
  reloadNuxtApp({ force: true })
  return true
}

// Estado do WebLab no cliente. Mesmo shape de useRoomTasks/useChallenges
// (nunca Pinia). O motor (VirtualServer) e sincrono e deterministico; aqui so
// guardamos refs e orquestramos navegacao/replay/reset + o historico do proxy.
export function useWebLab(slug: string) {
  const spec = shallowRef<WebLabSpec | null>(null)
  const server = shallowRef<VirtualServer | null>(null)
  const currentResponse = shallowRef<VirtualResponse | null>(null)
  const currentPath = ref('')
  const loading = ref(true)
  const error = ref<string | null>(null)
  // Collaborator OOB: dominio da sessao + hits recebidos (SSRF/vulns cegas).
  const collaboratorDomain = ref('')
  const collaboratorHits = ref<OobHit[]>([])

  // Ferramentas do proxy (historico + captura + intercept + evidencias). O
  // intercept retido e encaminhado chamando deliverNavigation (mesmo caminho do
  // navigate), mantendo tudo no VirtualServer em memoria.
  const proxy = useProxyTools(deliverNavigation)
  const history = proxy.history

  // Objetivos concluidos ficam "grudados": acumulam num Set que so cresce conforme
  // o historico recebe requisicoes, para que limpar o historico (botao Limpar do
  // proxy) nao desfaca o progresso ja feito. So o reset() do lab zera.
  const stickyObjectives = ref<Set<string>>(new Set())
  watch(history, (entries) => {
    const done = completedObjectiveIds(spec.value?.objectives ?? [], entries)
    if (done.size === 0) return
    stickyObjectives.value = new Set([...stickyObjectives.value, ...done])
  })

  function syncOob() {
    const srv = server.value
    collaboratorHits.value = srv ? [...srv.oobLog] : []
  }

  // Envia uma requisicao pelo motor e registra no historico com a origem,
  // devolvendo a resposta. Nao mexe na view do navegador - e o que o Repeater usa
  // para reenviar sem sair da pagina atual.
  function send(req: VirtualRequest, source = 'Repeater'): VirtualResponse | null {
    const srv = server.value
    if (!srv) return null
    const res = srv.handle(req)
    proxy.record(req.method, req.path, req.body, res, source)
    syncOob()
    return res
  }

  // Envia de fato pelo motor como requisicao do navegador e atualiza a view
  // (pagina atual). E o alvo do intercept: encaminhar uma requisicao retida cai
  // exatamente aqui.
  function deliverNavigation(req: VirtualRequest): void {
    const res = send(req, 'Browser')
    if (!res) return
    currentResponse.value = res
    currentPath.value = req.path
  }

  // Navegacao do navegador: com o intercept ligado a requisicao e retida na fila;
  // caso contrario vai direto pelo motor.
  function navigate(method: string, path: string, body?: Record<string, string>) {
    const req: VirtualRequest = { method, path, body }
    if (proxy.queueIntercept(req)) return
    deliverNavigation(req)
  }

  function replay(entry: TranscriptEntry) {
    navigate(entry.method, entry.path, entry.request_body)
  }

  function reset() {
    const srv = server.value
    const loaded = spec.value
    if (!srv || !loaded) return
    srv.reset()
    proxy.clearHistory()
    proxy.clearPending()
    stickyObjectives.value = new Set()
    syncOob()
    // Entra direto (sem passar pelo intercept) para garantir a tela inicial.
    deliverNavigation({ method: 'GET', path: loaded.site.entry_path })
  }

  function init(): Promise<void> {
    loading.value = true
    error.value = null
    const token = `c${crypto.randomUUID().replace(/-/g, '').slice(0, 5)}`
    return loadWebLabSpec(slug)
      .then((loaded) => {
        if (import.meta.client) sessionStorage.removeItem(`weblab-stale-reload:${slug}`)
        spec.value = loaded
        const srv = new VirtualServer(loaded, { collaboratorToken: token })
        server.value = srv
        collaboratorDomain.value = srv.collaborator
        // Carga inicial entra direto, sem passar pelo intercept.
        deliverNavigation({ method: 'GET', path: loaded.site.entry_path })
      })
      .catch((e: unknown) => {
        const message = e instanceof Error ? e.message : 'Falha ao carregar o WebLab'
        if (message.includes('spec nao encontrado') && reloadIfStaleSpec(slug)) return
        error.value = message
      })
      .finally(() => {
        loading.value = false
      })
  }

  const hostname = computed(() => spec.value?.site.hostname ?? '')
  const title = computed(() => spec.value?.site.title ?? '')
  const completedObjectives = computed<Set<string>>(() => stickyObjectives.value)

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
    // Ferramentas do proxy expostas para o ProxyApp.
    recording: proxy.recording,
    interceptOn: proxy.interceptOn,
    pendingIntercepts: proxy.pendingIntercepts,
    evidence: proxy.evidence,
    clearHistory: proxy.clearHistory,
    forwardIntercept: proxy.forwardIntercept,
    dropIntercept: proxy.dropIntercept,
    addEvidence: proxy.addEvidence,
    removeEvidence: proxy.removeEvidence,
    init,
    navigate,
    send,
    replay,
    reset
  }
}
