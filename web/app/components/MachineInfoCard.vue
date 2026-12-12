<script setup lang="ts">
const props = defineProps<{
  lessonHashid: string
  labType: string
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

const resolvedTemplateId = ref<string | null>(null)
const templateName = ref('')
const session = ref<LabSession | null>(null)
const vpnConfig = ref<VpnStatus | null | undefined>(undefined)
const loading = ref(false)
const initialLoading = ref(true)
const remainingSeconds = ref(0)
const expanded = ref(true)
const ipRevealed = ref(false)
const ipRevealCountdown = ref(0)
let timerInterval: ReturnType<typeof setInterval> | null = null
let pollInterval: ReturnType<typeof setInterval> | null = null
let ipRevealInterval: ReturnType<typeof setInterval> | null = null
const copied = ref(false)

const provisionSteps = [
  { label: 'Alocando recursos', icon: 'i-lucide-cpu' },
  { label: 'Configurando rede', icon: 'i-lucide-network' },
  { label: 'Iniciando servicos', icon: 'i-lucide-container' },
  { label: 'Verificando conectividade', icon: 'i-lucide-wifi' }
]
const currentStep = ref(0)

async function resolveTemplate() {
  if (!props.labType) return
  try {
    const res = await $api<{ templates: { id: string, name: string }[] }>('/v1/labs/templates')
    const match = res.templates.find(t => t.name.toLowerCase() === props.labType.toLowerCase())
    if (match) {
      resolvedTemplateId.value = match.id
      templateName.value = match.name
    }
  } catch { /* best-effort */ }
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
        ipRevealed.value = true
        startTimer()
      } else if (active.status === 'provisioning') {
        currentStep.value = provisionSteps.length - 1
        startPolling(true)
      }
    }
  } catch (e: unknown) {
    const err = e as Record<string, unknown>
    if (err?.status !== 401 && err?.statusCode !== 401) {
      console.warn('[MachineInfoCard] checkActiveSession failed:', e)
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
  currentStep.value = 0
  ipRevealed.value = false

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
      startIpReveal()
      startTimer()
    }
  } catch (e: unknown) {
    loading.value = false
    const err = e as Record<string, Record<string, Record<string, string>>>
    const msg = err?.data?.error?.message || 'Erro ao iniciar ambiente'
    toast.add({ title: msg, color: 'error' })
  }
}

function startPolling(resuming = false) {
  let stepTimer: ReturnType<typeof setInterval> | null = null

  if (!resuming) {
    currentStep.value = 0
    stepTimer = setInterval(() => {
      if (currentStep.value < provisionSteps.length - 1) {
        currentStep.value++
      }
    }, 2500)
  }

  pollInterval = setInterval(async () => {
    try {
      const data = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value?.id}`)
      if (data.session.status === 'running') {
        if (stepTimer) clearInterval(stepTimer)
        clearInterval(pollInterval!)
        pollInterval = null
        currentStep.value = provisionSteps.length
        session.value = data.session
        loading.value = false
        startIpReveal()
        startTimer()
      }
      if (['failed', 'terminated', 'expired'].includes(data.session.status)) {
        if (stepTimer) clearInterval(stepTimer)
        clearInterval(pollInterval!)
        pollInterval = null
        session.value = null
      }
    } catch { /* retry */ }
  }, 3000)
}

function startIpReveal() {
  ipRevealCountdown.value = 10
  ipRevealInterval = setInterval(() => {
    ipRevealCountdown.value--
    if (ipRevealCountdown.value <= 0) {
      clearInterval(ipRevealInterval!)
      ipRevealInterval = null
      ipRevealed.value = true
    }
  }, 1000)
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

const timerDisplay = computed(() => {
  const h = Math.floor(remainingSeconds.value / 3600)
  const m = Math.floor((remainingSeconds.value % 3600) / 60)
  const s = remainingSeconds.value % 60
  return `${h}h ${String(m).padStart(2, '0')}min ${String(s).padStart(2, '0')}s`
})

const isUrgent = computed(() => remainingSeconds.value <= 300 && remainingSeconds.value > 0)

async function stopLab() {
  if (!session.value) return
  try {
    await $api(`/v1/labs/sessions/${session.value.id}`, { method: 'DELETE' })
    session.value = null
    remainingSeconds.value = 0
    ipRevealed.value = false
    clearInterval(timerInterval!)
    clearInterval(ipRevealInterval!)
    timerInterval = null
    toast.add({ title: 'Ambiente encerrado', color: 'neutral' })
  } catch {
    toast.add({ title: 'Erro ao encerrar ambiente', color: 'error' })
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
  if (ipRevealInterval) clearInterval(ipRevealInterval)
})
</script>

<template>
  <!-- Loading skeleton -->
  <div
    v-if="initialLoading"
    class="rounded-lg border border-white/[0.06] bg-[#0d1117]"
  >
    <div class="px-4 py-3 flex items-center gap-3">
      <div class="w-5 h-5 rounded bg-white/[0.06] animate-pulse" />
      <div class="h-3.5 w-40 rounded bg-white/[0.06] animate-pulse" />
    </div>
  </div>

  <!-- No VPN configured -->
  <div
    v-else-if="!vpnConfig"
    class="rounded-lg border border-amber-500/15 bg-[#0d1117]"
  >
    <div class="px-4 py-3 flex items-center justify-between">
      <div class="flex items-center gap-3">
        <UIcon
          name="i-lucide-shield-alert"
          class="w-4 h-4 text-amber-400/70"
        />
        <div>
          <p class="text-sm font-medium text-white/80">
            VPN nao configurada
          </p>
          <p class="text-xs text-white/30 mt-0.5">
            Necessaria para acessar o ambiente
          </p>
        </div>
      </div>
      <NuxtLink
        to="/conectividade"
        class="px-3 py-1.5 rounded-md bg-white/[0.06] border border-white/[0.08] text-xs font-medium text-white/60 hover:text-white hover:border-white/[0.15] transition-colors"
      >
        Configurar
      </NuxtLink>
    </div>
  </div>

  <!-- Main card -->
  <div
    v-else
    class="rounded-lg border border-white/[0.06] bg-[#0d1117] overflow-hidden"
  >
    <!-- Header (always visible, clickable to expand/collapse) -->
    <button
      class="w-full px-4 py-3 flex items-center justify-between hover:bg-white/[0.02] transition-colors"
      @click="expanded = !expanded"
    >
      <div class="flex items-center gap-3">
        <UIcon
          name="i-lucide-server"
          class="w-4 h-4 text-white/30"
        />
        <span class="text-sm font-medium text-white/70">Ambiente de laboratório</span>
        <!-- Status badge -->
        <span
          v-if="session?.status === 'running'"
          class="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-emerald-500/10 border border-emerald-500/20"
        >
          <span class="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
          <span class="text-[10px] font-semibold text-emerald-400 uppercase tracking-wider">Ativo</span>
        </span>
        <span
          v-else-if="loading"
          class="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-blue-500/10 border border-blue-500/20"
        >
          <UIcon
            name="i-lucide-loader-2"
            class="w-3 h-3 text-blue-400 animate-spin"
          />
          <span class="text-[10px] font-semibold text-blue-400 uppercase tracking-wider">Provisionando</span>
        </span>
      </div>
      <UIcon
        name="i-lucide-chevron-down"
        class="w-4 h-4 text-white/20 transition-transform duration-200"
        :class="{ 'rotate-180': expanded }"
      />
    </button>

    <!-- Collapsible body -->
    <Transition name="accordion">
      <div
        v-if="expanded"
        class="border-t border-white/[0.06]"
      >
        <!-- Idle state -->
        <div
          v-if="!session && !loading"
          class="p-4"
        >
          <div class="flex items-center justify-between">
            <div>
              <p class="text-sm text-white/50">
                {{ templateName || 'Maquina-alvo' }}
              </p>
              <p class="text-xs text-white/25 mt-1">
                Ambiente isolado - duracao de 1 hora
              </p>
            </div>
            <button
              class="flex items-center gap-2 px-4 py-2 rounded-md bg-emerald-500/90 text-sm font-semibold text-black hover:bg-emerald-400 transition-colors"
              @click="startLab"
            >
              <UIcon
                name="i-lucide-play"
                class="w-4 h-4"
              />
              Iniciar
            </button>
          </div>
        </div>

        <!-- Provisioning -->
        <div
          v-else-if="loading"
          class="p-4"
        >
          <div class="space-y-2">
            <div
              v-for="(step, i) in provisionSteps"
              :key="i"
              class="flex items-center gap-3 py-1.5"
            >
              <div class="w-5 h-5 flex items-center justify-center shrink-0">
                <UIcon
                  v-if="i < currentStep || currentStep >= provisionSteps.length"
                  name="i-lucide-check"
                  class="w-4 h-4 text-emerald-400"
                />
                <UIcon
                  v-else-if="i === currentStep"
                  name="i-lucide-loader-2"
                  class="w-4 h-4 text-blue-400 animate-spin"
                />
                <div
                  v-else
                  class="w-1.5 h-1.5 rounded-full bg-white/10"
                />
              </div>
              <span
                class="text-xs transition-colors"
                :class="i <= currentStep || currentStep >= provisionSteps.length ? 'text-white/60' : 'text-white/20'"
              >{{ step.label }}</span>
            </div>
          </div>
        </div>

        <!-- Running -->
        <div
          v-else-if="session?.status === 'running'"
          class="p-4"
        >
          <div class="grid grid-cols-[1fr_auto] gap-4">
            <!-- Info -->
            <div class="space-y-3">
              <!-- Machine name -->
              <div>
                <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-1">
                  Maquina
                </p>
                <p class="text-sm font-medium text-white/70">
                  {{ session.template?.name || templateName }}
                </p>
              </div>

              <!-- Target IP -->
              <div>
                <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-1">
                  Target IP
                </p>
                <div class="flex items-center gap-2">
                  <span
                    v-if="ipRevealed"
                    class="text-sm font-mono font-semibold text-white"
                  >{{ session.target_ip }}</span>
                  <span
                    v-else
                    class="text-sm font-mono text-emerald-400/70"
                  >Visivel em {{ ipRevealCountdown }}s</span>
                  <button
                    v-if="ipRevealed"
                    class="p-1 rounded hover:bg-white/[0.06] transition-colors"
                    title="Copiar IP"
                    @click="copyIp"
                  >
                    <UIcon
                      :name="copied ? 'i-lucide-check' : 'i-lucide-clipboard'"
                      class="w-3.5 h-3.5"
                      :class="copied ? 'text-emerald-400' : 'text-white/30'"
                    />
                  </button>
                </div>
              </div>

              <!-- Ports -->
              <div v-if="session.template?.exposed_ports?.length">
                <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-1">
                  Portas expostas
                </p>
                <div class="flex items-center gap-1.5">
                  <span
                    v-for="port in session.template.exposed_ports"
                    :key="port"
                    class="text-xs font-mono px-1.5 py-0.5 rounded bg-white/[0.04] text-white/50"
                  >{{ port }}</span>
                </div>
              </div>

              <!-- Timer -->
              <div>
                <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-1">
                  Expira em
                </p>
                <span
                  class="text-sm font-mono font-semibold"
                  :class="isUrgent ? 'text-red-400' : 'text-white/60'"
                >{{ timerDisplay }}</span>
              </div>
            </div>

            <!-- Actions (right side) -->
            <div class="flex flex-col gap-2 justify-end">
              <button
                class="px-3 py-1.5 rounded-md bg-white/[0.04] border border-white/[0.08] text-xs font-medium text-white/50 hover:text-white hover:border-white/[0.15] transition-colors whitespace-nowrap"
                @click="extendLab"
              >
                + 1 hora
              </button>
              <button
                class="px-3 py-1.5 rounded-md bg-red-500/8 border border-red-500/15 text-xs font-medium text-red-400/70 hover:text-red-400 hover:border-red-500/30 transition-colors"
                @click="stopLab"
              >
                Encerrar
              </button>
            </div>
          </div>
        </div>

        <!-- Expired -->
        <div
          v-else-if="session?.status === 'expired'"
          class="p-4"
        >
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3">
              <UIcon
                name="i-lucide-clock"
                class="w-4 h-4 text-white/25"
              />
              <p class="text-sm text-white/40">
                Sessao expirada
              </p>
            </div>
            <button
              class="px-3 py-1.5 rounded-md bg-white/[0.06] border border-white/[0.08] text-xs font-medium text-white/50 hover:text-white hover:border-white/[0.15] transition-colors"
              @click="session = null"
            >
              Reiniciar
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </div>
</template>

<style scoped>
.accordion-enter-active,
.accordion-leave-active {
  transition: all 0.2s ease;
  overflow: hidden;
}
.accordion-enter-from,
.accordion-leave-to {
  max-height: 0;
  opacity: 0;
}
.accordion-enter-to,
.accordion-leave-from {
  max-height: 400px;
  opacity: 1;
}
</style>
