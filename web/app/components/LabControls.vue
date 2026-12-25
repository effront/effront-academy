<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  lessonHashid: string
  templateId?: string
  labType?: string
  // Quando true, com a sessao rodando, embute o terminal real (xterm) no browser
  // via proxy do Nitro. Ligado por front_matter.lab em aulas de lab real.
  interactive?: boolean
}>()

const { $api } = useApi()
const toast = useToast()

interface LabSession {
  id: string
  template: { id: string, name: string, exposed_ports: number[] }
  target_ip: string
  status: 'provisioning' | 'running' | 'expired' | 'terminated'
  started_at: string
  expires_at: string
}

interface VpnStatus {
  configured: boolean
  active: boolean
  assigned_ip: string | null
}

const resolvedTemplateId = ref<string | null>(props.templateId || null)

const session = ref<LabSession | null>(null)
const vpnConfig = ref<VpnStatus | null | undefined>(undefined)
const loading = ref(false)
const initialLoading = ref(true)
const provisionProgress = ref(0)
const provisionMessage = ref<string | undefined>('')
const remainingSeconds = ref(0)
let timerInterval: ReturnType<typeof setInterval> | null = null
let pollInterval: ReturnType<typeof setInterval> | null = null
const copied = ref(false)

const provisionMessages = [
  'Preparando seu ambiente...',
  'Configurando rede isolada...',
  'Iniciando container...',
  'Quase pronto...'
]

async function resolveTemplate() {
  if (resolvedTemplateId.value) return
  if (!props.labType) return
  try {
    const res = await $api<{ templates: { id: string, name: string }[] }>('/v1/labs/templates')
    const match = res.templates.find(t => t.name.toLowerCase() === props.labType!.toLowerCase())
    if (match) resolvedTemplateId.value = match.id
  } catch { /* template resolution is best-effort */ }
}

async function checkVpn() {
  try {
    const data = await $api<VpnStatus>('/v1/labs/vpn/status')
    vpnConfig.value = data.configured ? data : null
  } catch {
    vpnConfig.value = null
  }
}

async function checkActiveSession() {
  try {
    const data = await $api<{ sessions: LabSession[] }>('/v1/labs/sessions/active')
    const active = data.sessions?.[0]
    if (active) {
      session.value = active
      if (active.status === 'running') {
        startTimer()
      } else if (active.status === 'provisioning') {
        startPolling()
      }
    }
  } catch (e: unknown) {
    const err = e as Record<string, unknown>
    if (err?.status !== 401 && err?.statusCode !== 401) {
      console.warn('[LabControls] checkActiveSession failed:', e)
    }
  }
}

async function startLab() {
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
  provisionMessage.value = provisionMessages[0]

  try {
    const data = await $api<{ session: LabSession }>('/v1/labs/sessions', {
      method: 'POST',
      body: { template_id: resolvedTemplateId.value, lesson_id: props.lessonHashid }
    })
    session.value = data.session

    if (data.session.status === 'provisioning') {
      startPolling()
    } else if (data.session.status === 'running') {
      loading.value = false
      startTimer()
      toast.add({ title: 'Lab iniciado', color: 'success' })
    }
  } catch (e: unknown) {
    loading.value = false
    const err = e as Record<string, Record<string, Record<string, string>>>
    const msg = err?.data?.error?.message || 'Erro ao iniciar lab'
    toast.add({ title: msg, color: 'error' })
  }
}

function startPolling() {
  let step = 0
  const fakeProgress = setInterval(() => {
    step++
    provisionProgress.value = Math.min(step * 8, 90)
    const msgIdx = Math.min(Math.floor(step / 3), provisionMessages.length - 1)
    provisionMessage.value = provisionMessages[msgIdx]
  }, 1000)

  pollInterval = setInterval(async () => {
    try {
      const data = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value?.id}`)
      if (data.session.status === 'running') {
        clearInterval(fakeProgress)
        clearInterval(pollInterval!)
        pollInterval = null
        provisionProgress.value = 100
        provisionMessage.value = 'Pronto!'
        session.value = data.session
        loading.value = false
        startTimer()
        toast.add({ title: 'Lab pronto', color: 'success' })
      }
    } catch { /* polling failure is retried automatically */ }
  }, 3000)
}

function startTimer() {
  if (!session.value?.expires_at) return
  updateRemaining()
  timerInterval = setInterval(updateRemaining, 1000)
}

function updateRemaining() {
  if (!session.value?.expires_at) return
  const diff = Math.max(0, Math.floor((new Date(session.value.expires_at).getTime() - Date.now()) / 1000))
  remainingSeconds.value = diff
  if (diff <= 0) {
    session.value!.status = 'expired'
    clearInterval(timerInterval!)
    timerInterval = null
  }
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

async function stopLab() {
  if (!session.value) return
  try {
    await $api(`/v1/labs/sessions/${session.value.id}`, { method: 'DELETE' })
    session.value = null
    remainingSeconds.value = 0
    clearInterval(timerInterval!)
    timerInterval = null
    toast.add({ title: 'Lab encerrado', color: 'neutral' })
  } catch {
    toast.add({ title: 'Erro ao encerrar lab', color: 'error' })
  }
}

async function extendLab() {
  if (!session.value) return
  try {
    const data = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value.id}/extend`, { method: 'POST' })
    session.value = data.session
    updateRemaining()
    toast.add({ title: '+1 hora adicionada', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    const msg = err?.data?.error?.message || 'Erro ao estender'
    toast.add({ title: msg, color: 'error' })
  }
}

function copyIp() {
  if (!session.value?.target_ip) return
  navigator.clipboard.writeText(session.value.target_ip)
  copied.value = true
  setTimeout(() => {
    copied.value = false
  }, 2000)
}

onMounted(async () => {
  await Promise.all([checkVpn(), checkActiveSession(), resolveTemplate()])
  initialLoading.value = false
})

onUnmounted(() => {
  if (timerInterval) clearInterval(timerInterval)
  if (pollInterval) clearInterval(pollInterval)
})
</script>

<template>
  <div class="mt-8">
    <!-- Loading initial state -->
    <div
      v-if="initialLoading"
      class="p-5 ef-card"
    >
      <div class="flex items-center gap-3">
        <div class="w-8 h-8 rounded-lg bg-white/[0.06] animate-pulse" />
        <div class="space-y-1.5 flex-1">
          <div class="h-3.5 w-32 rounded bg-white/[0.06] animate-pulse" />
          <div class="h-2.5 w-48 rounded bg-white/[0.04] animate-pulse" />
        </div>
      </div>
    </div>

    <!-- No VPN configured -->
    <div
      v-else-if="!vpnConfig"
      class="p-5 ef-card"
    >
      <div class="flex items-center gap-3 mb-3">
        <div class="w-8 h-8 rounded-lg bg-orange-500/10 flex items-center justify-center">
          <UIcon
            name="i-lucide-wifi-off"
            class="w-4 h-4 text-orange-400"
          />
        </div>
        <div>
          <p class="text-sm font-bold text-white">
            VPN não configurada
          </p>
          <p class="text-xs text-white/35">
            Configure sua VPN para acessar os laboratórios
          </p>
        </div>
      </div>
      <NuxtLink
        to="/conectividade"
        class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-white/[0.06] border border-white/[0.08] text-xs font-bold text-white/70 hover:text-white hover:border-white/[0.14] transition-all"
      >
        <UIcon
          name="i-lucide-settings"
          class="w-3.5 h-3.5"
        />
        Configurar VPN
      </NuxtLink>
    </div>

    <!-- Idle state - start lab -->
    <div
      v-else-if="!session && !loading"
      class="relative overflow-hidden rounded-xl"
      style="background: linear-gradient(135deg, rgba(16,185,129,0.08) 0%, rgba(16,185,129,0.02) 50%, rgba(0,0,0,0) 100%); border: 1px solid rgba(16,185,129,0.15);"
    >
      <div class="p-5">
        <div class="flex items-center gap-3 mb-4">
          <div class="w-8 h-8 rounded-lg bg-emerald-500/10 flex items-center justify-center">
            <UIcon
              name="i-lucide-server"
              class="w-4 h-4 text-emerald-400"
            />
          </div>
          <div>
            <p class="text-sm font-bold text-white">
              Laboratório disponível
            </p>
            <p class="text-xs text-white/35">
              Inicie uma máquina-alvo isolada para praticar
            </p>
          </div>
        </div>
        <button
          class="flex items-center justify-center gap-2 w-full px-4 py-3 rounded-lg bg-emerald-500 text-black font-bold text-sm transition-all duration-300 hover:bg-emerald-400 hover:shadow-[0_0_20px_rgba(16,185,129,0.2)] hover:-translate-y-0.5"
          @click="startLab"
        >
          <UIcon
            name="i-lucide-play"
            class="w-4 h-4"
          />
          Iniciar Lab
        </button>
      </div>
    </div>

    <!-- Provisioning -->
    <div
      v-else-if="loading"
      class="p-5 ef-card"
    >
      <div class="flex items-center gap-3 mb-4">
        <UIcon
          name="i-lucide-loader-2"
          class="w-5 h-5 text-emerald-400 animate-spin"
        />
        <p class="text-sm font-bold text-white">
          {{ provisionMessage }}
        </p>
      </div>
      <div class="w-full bg-white/[0.06] rounded-full h-2 overflow-hidden">
        <div
          class="h-full bg-emerald-500 rounded-full transition-all duration-500"
          :style="{ width: `${provisionProgress}%` }"
        />
      </div>
      <p class="text-xs text-white/25 mt-2 tabular-nums">
        {{ provisionProgress }}%
      </p>
    </div>

    <!-- Running -->
    <div
      v-else-if="session?.status === 'running'"
      class="relative overflow-hidden rounded-xl"
      style="background: linear-gradient(150deg, rgba(255,255,255,0.045), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
    >
      <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-emerald-500/50 via-emerald-500/20 to-transparent" />
      <div class="p-5">
        <div class="flex items-center justify-between mb-4">
          <div class="flex items-center gap-2">
            <div class="w-2 h-2 rounded-full bg-emerald-400 animate-pulse" />
            <p class="text-xs font-bold tracking-widest uppercase text-emerald-400/70">
              Lab ativo
            </p>
          </div>
          <span
            class="text-sm font-mono tabular-nums"
            :class="timerColor"
          >{{ timerDisplay }}</span>
        </div>

        <!-- Target info -->
        <div class="space-y-3 mb-4">
          <div class="flex items-center justify-between p-3 rounded-lg bg-white/[0.03] border border-white/[0.06]">
            <div>
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-0.5">
                Target IP
              </p>
              <p class="text-sm font-mono font-bold text-white">
                {{ session.target_ip }}
              </p>
            </div>
            <button
              class="flex items-center gap-1 px-2.5 py-1.5 rounded-md bg-white/[0.05] border border-white/[0.08] text-xs text-white/50 hover:text-white hover:border-white/[0.14] transition-all"
              @click="copyIp"
            >
              <UIcon
                :name="copied ? 'i-lucide-check' : 'i-lucide-copy'"
                class="w-3 h-3"
              />
              {{ copied ? 'Copiado' : 'Copiar' }}
            </button>
          </div>

          <div
            v-if="session.template?.exposed_ports?.length"
            class="flex items-center gap-2"
          >
            <p class="text-[10px] font-bold tracking-widest uppercase text-white/25">
              Portas:
            </p>
            <span
              v-for="port in session.template.exposed_ports"
              :key="port"
              class="text-xs font-mono px-2 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/50"
            >{{ port }}</span>
          </div>
        </div>

        <!-- Terminal real embutido (lab interativo): shell de verdade no browser -->
        <ClientOnly>
          <div
            v-if="interactive"
            class="mb-4 rounded-lg overflow-hidden border border-white/[0.08]"
            style="height: 340px;"
          >
            <RealTerminalApp :ws-path="terminalWsPath" />
          </div>
        </ClientOnly>

        <!-- Actions -->
        <div class="flex items-center gap-2">
          <button
            class="flex-1 flex items-center justify-center gap-2 px-3 py-2.5 rounded-lg bg-white/[0.04] border border-white/[0.08] text-xs font-bold text-white/50 hover:text-white hover:border-white/[0.14] transition-all"
            @click="extendLab"
          >
            <UIcon
              name="i-lucide-clock"
              class="w-3.5 h-3.5"
            />
            +1 hora
          </button>
          <button
            class="flex-1 flex items-center justify-center gap-2 px-3 py-2.5 rounded-lg bg-red-500/10 border border-red-500/20 text-xs font-bold text-red-400/70 hover:text-red-400 hover:border-red-500/30 transition-all"
            @click="stopLab"
          >
            <UIcon
              name="i-lucide-square"
              class="w-3.5 h-3.5"
            />
            Encerrar
          </button>
        </div>
      </div>
    </div>

    <!-- Expired -->
    <div
      v-else-if="session?.status === 'expired'"
      class="p-5 ef-card"
    >
      <div class="flex items-center gap-3 mb-4">
        <div class="w-8 h-8 rounded-lg bg-orange-500/10 flex items-center justify-center">
          <UIcon
            name="i-lucide-timer-off"
            class="w-4 h-4 text-orange-400"
          />
        </div>
        <div>
          <p class="text-sm font-bold text-white">
            Lab expirado
          </p>
          <p class="text-xs text-white/35">
            O tempo da sessão acabou
          </p>
        </div>
      </div>
      <button
        class="flex items-center justify-center gap-2 w-full px-4 py-2.5 rounded-lg bg-white/[0.06] border border-white/[0.08] text-xs font-bold text-white/60 hover:text-white hover:border-white/[0.14] transition-all"
        @click="session = null"
      >
        <UIcon
          name="i-lucide-rotate-cw"
          class="w-3.5 h-3.5"
        />
        Iniciar novamente
      </button>
    </div>
  </div>
</template>
