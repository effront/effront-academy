import { computed, onUnmounted, ref } from 'vue'
import type { LabSession, UseLabSessionOptions, VpnStatus } from './labSessionTypes'
import { useLabTimer } from './useLabTimer'
import { useLabProvisioning } from './useLabProvisioning'
import { useLabLiveness } from './useLabLiveness'

// Orquestrador do ciclo de vida de uma sessao de lab real (container + rede
// isolada), compartilhado entre o painel lateral e a casca de desktop
// (RealLabDesktop). Coordena VPN, template, start/stop/extend e tres dominios
// extraidos: timer (useLabTimer), provisionamento (useLabProvisioning) e liveness
// (useLabLiveness). Fonte unica de verdade do estado do lab.

// Reexporta os tipos: consumidores (ex.: LabStatusApp) importam LabSession daqui.
export type { LabSession, VpnStatus, UseLabSessionOptions } from './labSessionTypes'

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
  const copied = ref(false)
  const stopping = ref(false)

  const fetchSession = (id: string) => $api<{ session: LabSession }>(`/v1/labs/sessions/${id}`)

  const timer = useLabTimer(session)

  // Marca a sessao como morta no servidor (encerrada, expirada, falhou ou sumiu) e
  // transiciona a UI para a tela de fim, em vez de deixar barra e timer pendurados.
  function onSessionDied(st: LabSession['status']): void {
    timer.clearTimer()
    liveness.clearLiveness()
    timer.remainingSeconds.value = 0
    if (session.value) session.value = { ...session.value, status: st }
    toast.add({ title: 'A sessão do lab foi encerrada', color: 'warning' })
  }

  const liveness = useLabLiveness({
    session,
    fetchSession,
    onDead: onSessionDied,
    isStopping: () => stopping.value
  })

  function onProvisioned(s: LabSession): void {
    provisioning.stop()
    provisioning.markReady()
    session.value = s
    loading.value = false
    timer.startTimer()
    liveness.startLiveness()
    toast.add({ title: 'Lab pronto', color: 'success' })
  }

  function onProvisionFailed(s: LabSession): void {
    provisioning.stop()
    liveness.clearLiveness()
    loading.value = false
    session.value = s
    toast.add({ title: 'Falha ao provisionar o lab', color: 'error' })
  }

  const provisioning = useLabProvisioning({
    session,
    fetchSession,
    onRunning: onProvisioned,
    onFailed: onProvisionFailed
  })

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

  function onSessionLoaded(active: LabSession): void {
    session.value = active
    if (active.status === 'running') {
      timer.startTimer()
      liveness.startLiveness()
    } else if (active.status === 'provisioning') {
      loading.value = true
      provisioning.start()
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
    provisioning.reset()
    try {
      const data = await $api<{ session: LabSession }>('/v1/labs/sessions', {
        method: 'POST',
        body: { template_id: resolvedTemplateId.value, lesson_id: opts.lessonHashid }
      })
      session.value = data.session
      if (data.session.status === 'provisioning') provisioning.start()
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
      timer.remainingSeconds.value = 0
      timer.clearTimer()
      liveness.clearLiveness()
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
      timer.updateRemaining()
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
  const status = computed(() => session.value?.status ?? null)

  onUnmounted(() => {
    timer.clearTimer()
    provisioning.stop()
    liveness.clearLiveness()
  })

  return {
    session,
    vpnConfig,
    loading,
    initialLoading,
    provisionProgress: provisioning.provisionProgress,
    provisionMessage: provisioning.provisionMessage,
    remainingSeconds: timer.remainingSeconds,
    copied,
    stopping,
    resolvedTemplateId,
    terminalWsPath,
    timerDisplay: timer.timerDisplay,
    timerColor: timer.timerColor,
    status,
    init,
    startLab,
    stopLab,
    extendLab,
    copyIp,
    resetSession,
    revalidate: liveness.revalidate
  }
}
