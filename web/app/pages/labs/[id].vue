<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const route = useRoute()
const { $api } = useApi()
const toast = useToast()

const templateId = route.params.id as string

interface LabTemplate {
  id: string
  name: string
  docker_image: string
  ram_limit: number
  exposed_ports: number[]
  description: string
  difficulty: 'beginner' | 'intermediate' | 'advanced'
  category: string
}

interface LabSession {
  id: string
  template: { id: string, name: string, exposed_ports: number[] }
  target_ip: string
  status: 'provisioning' | 'running' | 'stopped' | 'error' | 'expired' | 'terminated'
  started_at: string
  expires_at: string
  server_region: string
}

const { data: template } = await useAsyncData(`lab-template-${templateId}`, async () => {
  const res = await $api<{ templates: LabTemplate[] }>('/v1/labs/templates')
  return res.templates.find(t => t.id === templateId) || null
})

if (!template.value) {
  throw createError({ statusCode: 404, message: 'Lab nao encontrado' })
}

const session = ref<LabSession | null>(null)
const loading = ref(false)
const stopping = ref(false)
const remainingSeconds = ref(0)
const ipRevealed = ref(false)
const ipRevealCountdown = ref(0)
const copied = ref(false)
const currentStep = ref(0)

let timerInterval: ReturnType<typeof setInterval> | null = null
let pollTimer: ReturnType<typeof setInterval> | null = null
let ipRevealInterval: ReturnType<typeof setInterval> | null = null

const provisionSteps = [
  { label: 'Alocando recursos' },
  { label: 'Configurando rede isolada' },
  { label: 'Iniciando servicos' },
  { label: 'Verificando conectividade' }
]

async function loadActiveSession() {
  try {
    const res = await $api<{ sessions: LabSession[] }>('/v1/labs/sessions/active')
    const active = res.sessions.find(s => s.template.id === templateId) || null
    session.value = active
    if (active?.status === 'running') {
      ipRevealed.value = true
      startTimer()
    } else if (active?.status === 'provisioning') {
      currentStep.value = provisionSteps.length - 1
      startPolling(true)
    }
  } catch { /* best-effort */ }
}

await loadActiveSession()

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

  pollTimer = setInterval(async () => {
    if (!session.value) {
      if (stepTimer) clearInterval(stepTimer)
      clearInterval(pollTimer!)
      pollTimer = null
      return
    }
    try {
      const res = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value.id}`)
      session.value = res.session
      if (res.session.status === 'running') {
        if (stepTimer) clearInterval(stepTimer)
        clearInterval(pollTimer!)
        pollTimer = null
        currentStep.value = provisionSteps.length
        loading.value = false
        startIpReveal()
        startTimer()
      }
      if (['stopped', 'error', 'failed', 'terminated'].includes(res.session.status)) {
        if (stepTimer) clearInterval(stepTimer)
        clearInterval(pollTimer!)
        pollTimer = null
        session.value = null
      }
    } catch {
      if (stepTimer) clearInterval(stepTimer)
      clearInterval(pollTimer!)
      pollTimer = null
    }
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

async function startLab() {
  loading.value = true
  currentStep.value = 0
  ipRevealed.value = false
  try {
    const res = await $api<{ session: LabSession }>('/v1/labs/sessions', {
      method: 'POST',
      body: { template_id: templateId }
    })
    session.value = res.session
    if (res.session.status === 'provisioning') {
      startPolling()
    } else if (res.session.status === 'running') {
      loading.value = false
      startIpReveal()
      startTimer()
    }
  } catch (e: unknown) {
    loading.value = false
    const err = e as { data?: { error?: { message?: string } } }
    toast.add({ title: err?.data?.error?.message || 'Erro ao iniciar ambiente', color: 'error' })
  }
}

async function stopLab() {
  if (!session.value) return
  stopping.value = true
  try {
    await $api(`/v1/labs/sessions/${session.value.id}`, { method: 'DELETE' })
    session.value = null
    remainingSeconds.value = 0
    ipRevealed.value = false
    clearInterval(timerInterval!)
    clearInterval(ipRevealInterval!)
    timerInterval = null
    toast.add({ title: 'Ambiente encerrado', color: 'neutral' })
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    toast.add({ title: err?.data?.error?.message || 'Erro ao encerrar', color: 'error' })
  } finally {
    stopping.value = false
  }
}

async function extendLab() {
  if (!session.value) return
  try {
    const res = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value.id}/extend`, { method: 'POST' })
    session.value = res.session
    updateRemaining()
    toast.add({ title: '+1 hora adicionada', color: 'success' })
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    toast.add({ title: err?.data?.error?.message || 'Erro ao estender', color: 'error' })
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

const difficultyConfig: Record<string, { label: string, color: string, bg: string, border: string }> = {
  beginner: { label: 'Iniciante', color: 'text-emerald-400', bg: 'bg-emerald-500/10', border: 'border-emerald-500/20' },
  intermediate: { label: 'Intermediario', color: 'text-orange-400', bg: 'bg-orange-500/10', border: 'border-orange-500/20' },
  advanced: { label: 'Avancado', color: 'text-red-400', bg: 'bg-red-500/10', border: 'border-red-500/20' }
}

onUnmounted(() => {
  if (timerInterval) clearInterval(timerInterval)
  if (pollTimer)
    clearInterval(pollTimer)
  if (ipRevealInterval) clearInterval(ipRevealInterval)
})
</script>

<template>
  <div
    v-if="template"
    class="py-16 px-6"
  >
    <div class="max-w-3xl mx-auto">
      <!-- Breadcrumb -->
      <div class="flex items-center gap-2 text-xs text-white/30 mb-8">
        <NuxtLink
          to="/labs"
          class="hover:text-white/60 transition-colors"
        >
          Laboratórios
        </NuxtLink>
        <span>/</span>
        <span class="text-white/50">{{ template.name }}</span>
      </div>

      <!-- Header -->
      <div class="flex items-start gap-4 mb-8">
        <div class="w-14 h-14 rounded-xl bg-[#0d1117] border border-white/[0.06] flex items-center justify-center shrink-0">
          <UIcon
            name="i-lucide-server"
            class="w-7 h-7 text-white/20"
          />
        </div>
        <div>
          <h1 class="text-xl font-bold tracking-tight text-white">
            {{ template.name }}
          </h1>
          <div class="flex items-center gap-3 mt-1.5">
            <span
              v-if="difficultyConfig[template.difficulty]"
              class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border"
              :class="[difficultyConfig[template.difficulty]!.color, difficultyConfig[template.difficulty]!.bg, difficultyConfig[template.difficulty]!.border]"
            >{{ difficultyConfig[template.difficulty]!.label }}</span>
            <span
              v-if="template.category"
              class="text-[10px] text-white/25 uppercase tracking-wider"
            >{{ template.category }}</span>
          </div>
        </div>
      </div>

      <!-- Description -->
      <div class="rounded-lg border border-white/[0.06] bg-[#0d1117] p-5 mb-5">
        <p class="text-sm text-white/45 leading-relaxed">
          {{ template.description }}
        </p>
        <div class="flex items-center gap-6 mt-4 text-xs text-white/25">
          <div class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-hard-drive"
              class="w-3.5 h-3.5"
            />
            <span>{{ template.ram_limit }} MB RAM</span>
          </div>
          <div class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-network"
              class="w-3.5 h-3.5"
            />
            <span>Portas: {{ template.exposed_ports.join(', ') }}</span>
          </div>
        </div>
      </div>

      <!-- Session card -->
      <div class="rounded-lg border border-white/[0.06] bg-[#0d1117] overflow-hidden">
        <!-- Header -->
        <div class="px-5 py-3.5 border-b border-white/[0.06] flex items-center justify-between">
          <div class="flex items-center gap-3">
            <UIcon
              name="i-lucide-terminal"
              class="w-4 h-4 text-white/25"
            />
            <span class="text-sm font-medium text-white/60">Ambiente</span>
            <span
              v-if="session?.status === 'running'"
              class="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-emerald-500/10 border border-emerald-500/20"
            >
              <span class="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
              <span class="text-[10px] font-semibold text-emerald-400 uppercase tracking-wider">Ativo</span>
            </span>
            <span
              v-else-if="loading || session?.status === 'provisioning'"
              class="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-blue-500/10 border border-blue-500/20"
            >
              <UIcon
                name="i-lucide-loader-2"
                class="w-3 h-3 text-blue-400 animate-spin"
              />
              <span class="text-[10px] font-semibold text-blue-400 uppercase tracking-wider">Provisionando</span>
            </span>
          </div>
          <span
            v-if="session?.status === 'running'"
            class="text-xs font-mono tabular-nums"
            :class="isUrgent ? 'text-red-400' : 'text-white/30'"
          >{{ timerDisplay }}</span>
        </div>

        <!-- Idle -->
        <div
          v-if="!session && !loading"
          class="p-6 text-center"
        >
          <p class="text-sm text-white/35 mb-5">
            Inicie o container para praticar. O ambiente ficara disponivel por 1 hora na sua rede VPN.
          </p>
          <button
            class="inline-flex items-center gap-2 px-6 py-2.5 rounded-md bg-emerald-500/90 text-sm font-semibold text-black hover:bg-emerald-400 transition-colors"
            @click="startLab"
          >
            <UIcon
              name="i-lucide-play"
              class="w-4 h-4"
            />
            Iniciar ambiente
          </button>
        </div>

        <!-- Provisioning -->
        <div
          v-else-if="loading || session?.status === 'provisioning'"
          class="p-5"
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
                :class="i <= currentStep ? 'text-white/60' : 'text-white/20'"
              >{{ step.label }}</span>
            </div>
          </div>
        </div>

        <!-- Running -->
        <div
          v-else-if="session?.status === 'running'"
          class="p-5"
        >
          <div class="grid grid-cols-2 gap-3 mb-5">
            <!-- Target IP -->
            <div class="rounded-md bg-white/[0.02] border border-white/[0.05] p-4">
              <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-2">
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
                  class="p-1 rounded hover:bg-white/[0.06] transition-colors ml-auto"
                  title="Copiar IP"
                  @click="copyIp"
                >
                  <UIcon
                    :name="copied ? 'i-lucide-check' : 'i-lucide-clipboard'"
                    class="w-3.5 h-3.5"
                    :class="copied ? 'text-emerald-400' : 'text-white/25'"
                  />
                </button>
              </div>
            </div>

            <!-- Ports -->
            <div class="rounded-md bg-white/[0.02] border border-white/[0.05] p-4">
              <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-2">
                Portas expostas
              </p>
              <div class="flex items-center gap-1.5">
                <span
                  v-for="port in session.template.exposed_ports"
                  :key="port"
                  class="text-sm font-mono font-semibold text-white"
                >{{ port }}</span>
              </div>
            </div>
          </div>

          <!-- Actions -->
          <div class="flex items-center gap-2">
            <button
              class="flex items-center gap-2 px-4 py-2 rounded-md bg-white/[0.04] border border-white/[0.08] text-xs font-medium text-white/50 hover:text-white hover:border-white/[0.15] transition-colors"
              @click="extendLab"
            >
              <UIcon
                name="i-lucide-clock"
                class="w-3.5 h-3.5"
              />
              + 1 hora
            </button>
            <button
              class="flex items-center gap-2 px-4 py-2 rounded-md bg-red-500/8 border border-red-500/15 text-xs font-medium text-red-400/70 hover:text-red-400 hover:border-red-500/30 transition-colors"
              :disabled="stopping"
              @click="stopLab"
            >
              <UIcon
                :name="stopping ? 'i-lucide-loader-2' : 'i-lucide-square'"
                class="w-3.5 h-3.5"
                :class="{ 'animate-spin': stopping }"
              />
              Encerrar
            </button>
          </div>
        </div>

        <!-- Expired -->
        <div
          v-else-if="session?.status === 'expired'"
          class="p-5"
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
    </div>
  </div>
</template>
