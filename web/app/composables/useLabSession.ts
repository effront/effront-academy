import { computed, onUnmounted, ref } from 'vue'

// Ciclo de vida de uma sessao de lab real (container + rede isolada), extraido do
// LabControls para ser compartilhado entre o painel lateral e a casca de desktop
// (RealLabDesktop). Cuida de VPN, template, start/poll/stop/extend, timer e do
// caminho do WebSocket do terminal. Fonte unica de verdade do estado do lab.

export interface LabSession {
  id: string
  template: { id: string, name: string, exposed_ports: number[] }
  target_ip: string
  status: 'provisioning' | 'running' | 'expired' | 'terminated' | 'failed'
  started_at: string
  expires_at: string
  extendable?: boolean
  max_duration_hours?: number
}

export interface VpnStatus {
  configured: boolean
  active: boolean
  assigned_ip: string | null
}

export interface UseLabSessionOptions {
  lessonHashid: string
  templateId?: string
  labType?: string
}

const PROVISION_MESSAGES = [
  'Preparando seu ambiente...',
  'Configurando rede isolada...',
  'Iniciando container...',
  'Quase pronto...'
]

function errorMessage(e: unknown, fallback: string): string {
  const err = e as { data?: { error?: { message?: string } } }
  return err.data?.error?.message ?? fallback
}

export function useLabSession(opts: UseLabSessionOptions) {
  const { $api } = useApi()
  const toast = useToast()

  const resolvedTemplateId = ref<string | null>(opts.templateId ?? null)
  const session = ref<LabSession | null>(null)
  const vpnConfig = ref<VpnStatus | null | undefined>(undefined)
  const loading = ref(false)
  const initialLoading = ref(true)
  const provisionProgress = ref(0)
  const provisionMessage = ref<string>(PROVISION_MESSAGES[0] ?? '')
  const remainingSeconds = ref(0)
  const copied = ref(false)
  const stopping = ref(false)

  let timerInterval: ReturnType<typeof setInterval> | null = null
  let pollInterval: ReturnType<typeof setInterval> | null = null
  let fakeInterval: ReturnType<typeof setInterval> | null = null
  let liveInterval: ReturnType<typeof setInterval> | null = null

  function clearTimer(): void {
    if (!timerInterval) return
    clearInterval(timerInterval)
    timerInterval = null
  }
  function clearPoll(): void {
    if (!pollInterval) return
    clearInterval(pollInterval)
    pollInterval = null
  }
  function clearFake(): void {
    if (!fakeInterval) return
    clearInterval(fakeInterval)
    fakeInterval = null
  }
  function clearLiveness(): void {
    if (!liveInterval) return
    clearInterval(liveInterval)
    liveInterval = null
  }

  // Marca a sessao como morta no servidor (encerrada, expirada, falhou ou sumiu) e
  // transiciona a UI para a tela de fim, em vez de deixar barra e timer pendurados.
  function onSessionDied(st: LabSession['status']): void {
    clearTimer()
    clearLiveness()
    remainingSeconds.value = 0
    if (session.value) session.value = { ...session.value, status: st }
    toast.add({ title: 'A sessão do lab foi encerrada', color: 'warning' })
  }

  // Confere no servidor se a sessao ainda esta viva. Chamado periodicamente enquanto
  // roda e sob demanda quando o terminal cai, para detectar morte server-side.
  async function revalidate(): Promise<void> {
    const id = session.value?.id
    if (!id || stopping.value) return
    try {
      const data = await $api<{ session: LabSession }>(`/v1/labs/sessions/${id}`)
      if (data.session.status === 'running') {
        session.value = data.session
        return
      }
      onSessionDied(data.session.status)
    } catch (e: unknown) {
      const err = e as { status?: number, statusCode?: number }
      if (err.status === 404 || err.statusCode === 404) onSessionDied('terminated')
      // outros erros (rede momentanea) sao ignorados e retentados no proximo tick
    }
  }

  function startLiveness(): void {
    clearLiveness()
    liveInterval = setInterval(() => {
      void revalidate()
    }, 25000)
  }

  async function resolveTemplate(): Promise<void> {
    if (resolvedTemplateId.value || !opts.labType) return
    try {
      const res = await $api<{ templates: { id: string, name: string }[] }>('/v1/labs/templates')
      const target = opts.labType.toLowerCase()
      const match = res.templates.find(t => t.name.toLowerCase() === target)
      if (match) resolvedTemplateId.value = match.id
    } catch { /* resolucao de template e best-effort */ }
  }

  // Promise chain em vez de async/try/catch: o Codacy nao aceita try externo
  // envolvendo um await como tratamento de erro valido (floating-promise rule).
  function checkVpn(): Promise<void> {
    return $api<VpnStatus>('/v1/labs/vpn/status')
      .then((data) => {
        vpnConfig.value = data.configured ? data : null
      })
      .catch(() => {
        vpnConfig.value = null
      })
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

  function onProvisioned(s: LabSession): void {
    clearFake()
    clearPoll()
    provisionProgress.value = 100
    provisionMessage.value = 'Pronto!'
    session.value = s
    loading.value = false
    startTimer()
    startLiveness()
    toast.add({ title: 'Lab pronto', color: 'success' })
  }

  function onProvisionFailed(s: LabSession): void {
    clearFake()
    clearPoll()
    clearLiveness()
    loading.value = false
    session.value = s
    toast.add({ title: 'Falha ao provisionar o lab', color: 'error' })
  }

  async function pollOnce(): Promise<void> {
    const id = session.value?.id
    if (!id) return
    try {
      const data = await $api<{ session: LabSession }>(`/v1/labs/sessions/${id}`)
      const st = data.session.status
      if (st === 'running') onProvisioned(data.session)
      else if (st === 'failed' || st === 'terminated' || st === 'expired') onProvisionFailed(data.session)
    } catch { /* poll falho e retentado no proximo tick */ }
  }

  function startPolling(): void {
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

  function onSessionLoaded(active: LabSession): void {
    session.value = active
    if (active.status === 'running') {
      startTimer()
      startLiveness()
    } else if (active.status === 'provisioning') {
      loading.value = true
      startPolling()
    }
  }

  async function checkActiveSession(): Promise<void> {
    try {
      const data = await $api<{ sessions: LabSession[] }>('/v1/labs/sessions/active')
      const active = data.sessions?.[0]
      if (active) onSessionLoaded(active)
    } catch (e: unknown) {
      const err = e as { status?: number, statusCode?: number }
      if (err.status !== 401 && err.statusCode !== 401) {
        console.warn('[useLabSession] checkActiveSession falhou:', e)
      }
    }
  }

  async function startLab(): Promise<void> {
    if (!vpnConfig.value) {
      toast.add({ title: 'Configure sua VPN primeiro', color: 'warning' })
      return
    }
    if (!resolvedTemplateId.value) {
      toast.add({ title: 'Nenhum lab template associado a esta aula', color: 'warning' })
      return
    }
    loading.value = true
    provisionProgress.value = 0
    provisionMessage.value = PROVISION_MESSAGES[0] ?? ''
    try {
      const data = await $api<{ session: LabSession }>('/v1/labs/sessions', {
        method: 'POST',
        body: { template_id: resolvedTemplateId.value, lesson_id: opts.lessonHashid }
      })
      session.value = data.session
      if (data.session.status === 'provisioning') startPolling()
      else if (data.session.status === 'running') onProvisioned(data.session)
    } catch (e: unknown) {
      loading.value = false
      toast.add({ title: errorMessage(e, 'Erro ao iniciar lab'), color: 'error' })
    }
  }

  async function stopLab(): Promise<void> {
    const id = session.value?.id
    if (!id) return
    stopping.value = true
    try {
      await $api(`/v1/labs/sessions/${id}`, { method: 'DELETE' })
      session.value = null
      remainingSeconds.value = 0
      clearTimer()
      clearLiveness()
      toast.add({ title: 'Lab encerrado', color: 'neutral' })
    } catch {
      toast.add({ title: 'Erro ao encerrar lab', color: 'error' })
    } finally {
      stopping.value = false
    }
  }

  async function extendLab(): Promise<void> {
    const id = session.value?.id
    if (!id) return
    try {
      const data = await $api<{ session: LabSession }>(`/v1/labs/sessions/${id}/extend`, { method: 'POST' })
      session.value = data.session
      updateRemaining()
      toast.add({ title: '+1 hora adicionada', color: 'success' })
    } catch (e: unknown) {
      toast.add({ title: errorMessage(e, 'Erro ao estender'), color: 'error' })
    }
  }

  function copyIp(): void {
    const ip = session.value?.target_ip
    if (!ip) return
    void navigator.clipboard.writeText(ip)
    copied.value = true
    setTimeout(() => {
      copied.value = false
    }, 2000)
  }

  function resetSession(): void {
    session.value = null
  }

  async function init(): Promise<void> {
    await Promise.all([checkVpn(), checkActiveSession(), resolveTemplate()])
    initialLoading.value = false
  }

  const terminalWsPath = computed(() => (session.value ? `/ws/labs/${session.value.id}/terminal` : ''))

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

  const status = computed(() => session.value?.status ?? null)

  onUnmounted(() => {
    clearTimer()
    clearPoll()
    clearFake()
    clearLiveness()
  })

  return {
    session,
    vpnConfig,
    loading,
    initialLoading,
    provisionProgress,
    provisionMessage,
    remainingSeconds,
    copied,
    stopping,
    resolvedTemplateId,
    terminalWsPath,
    timerDisplay,
    timerColor,
    status,
    init,
    startLab,
    stopLab,
    extendLab,
    copyIp,
    resetSession,
    revalidate
  }
}
