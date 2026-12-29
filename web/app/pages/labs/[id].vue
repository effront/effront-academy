<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const route = useRoute()
const { $api } = useApi()
const toast = useToast()

const templateId = route.params.id as string

interface LabInfo {
  what_is?: string | null
  who_for?: string | null
  synopsis?: string | null
  source_url?: string | null
  gain?: string[] | null
  skills?: string[] | null
  creator?: { name?: string | null, linkedin?: string | null } | null
}

interface LabTemplate {
  id: string
  name: string
  docker_image: string
  ram_limit: number
  exposed_ports: number[]
  description: string
  difficulty: string
  category: string
  learning_objectives?: string[] | null
  lab_info?: LabInfo | null
  story?: string | null
  banner?: string | null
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

const { data: template } = useAsyncData(`lab-template-${templateId}`, async () => {
  const res = await $api<{ templates: LabTemplate[] }>('/v1/labs/templates')
  return res.templates.find(t => t.id === templateId) || null
},
{ server: false }
)

const session = ref<LabSession | null>(null)
const loading = ref(false)
const stopping = ref(false)
const remainingSeconds = ref(0)
const ipRevealed = ref(false)
const ipRevealCountdown = ref(0)
const currentStep = ref(0)
const activeTab = ref('overview')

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

const objectives = computed(() => template.value?.learning_objectives ?? [])
const labInfo = computed(() => template.value?.lab_info ?? null)
const story = computed(() => template.value?.story ?? '')

const hasLabInfo = computed(() => {
  const info = labInfo.value
  if (!info) return false
  return Boolean(
    info.what_is || info.who_for || info.synopsis
    || info.gain?.length || info.skills?.length || info.creator?.name
  )
})

const hasAbout = computed(() => objectives.value.length > 0 || hasLabInfo.value || Boolean(story.value))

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
    <div class="max-w-6xl mx-auto">
      <!-- Breadcrumb -->
      <div class="flex items-center gap-2 text-xs text-ef-subdued mb-8">
        <NuxtLink
          to="/labs"
          class="hover:text-ef-secondary transition-colors"
        >
          Laboratórios
        </NuxtLink>
        <span>/</span>
        <span class="text-ef-secondary">{{ template.name }}</span>
      </div>

      <!-- Hero: banner do lab (quando houver), na proporcao natural pra nao cortar -->
      <div
        v-if="template.banner"
        class="relative mb-8 rounded-2xl overflow-hidden border border-ef-secondary"
      >
        <img
          :src="template.banner"
          :alt="template.name"
          class="block w-full h-auto"
        >
        <div class="pointer-events-none absolute inset-x-0 bottom-0 h-1/3 bg-gradient-to-t from-black/30 to-transparent" />
      </div>

      <!-- Header -->
      <div class="flex items-start gap-4 mb-8">
        <div class="w-14 h-14 rounded-xl bg-ef-container border border-ef-primary flex items-center justify-center shrink-0">
          <UIcon
            name="i-lucide-server"
            class="w-7 h-7 text-ef-hint"
          />
        </div>
        <div>
          <h1 class="text-xl font-bold tracking-tight text-white">
            {{ template.name }}
          </h1>
          <div class="flex items-center gap-3 mt-1.5">
            <DifficultyBadge
              v-if="template.difficulty"
              :difficulty="template.difficulty"
            />
            <span
              v-if="template.category"
              class="text-[10px] text-ef-hint uppercase tracking-wider"
            >{{ template.category }}</span>
          </div>
        </div>
      </div>

      <div class="grid lg:grid-cols-[1fr_340px] gap-6 items-start">
        <!-- Coluna principal -->
        <div class="min-w-0">
          <EfTabs
            v-model="activeTab"
            :items="hasAbout
              ? [{ key: 'overview', label: 'Visão geral' }, { key: 'info', label: 'Info' }]
              : [{ key: 'overview', label: 'Visão geral' }]"
            class="mb-5"
          />

          <!-- Tab: Visão geral -->
          <div v-show="activeTab === 'overview'">
            <!-- Description -->
            <EfCard class="mb-5">
              <p class="text-sm text-ef-subdued leading-relaxed whitespace-pre-line">
                {{ template.description }}
              </p>
            </EfCard>

            <!-- Especificações -->
            <EfStatGrid
              :cols="3"
              class="mb-5"
            >
              <EfStatBox
                label="RAM"
                icon="i-lucide-hard-drive"
              >
                {{ template.ram_limit }} MB
              </EfStatBox>
              <EfStatBox
                label="Portas"
                icon="i-lucide-network"
              >
                <span class="font-mono">{{ template.exposed_ports.join(', ') }}</span>
              </EfStatBox>
              <EfStatBox
                label="Imagem"
                icon="i-lucide-box"
              >
                <span class="font-mono text-xs break-all">{{ template.docker_image }}</span>
              </EfStatBox>
            </EfStatGrid>
          </div>

          <!-- Tab: Info -->
          <div
            v-show="activeTab === 'info'"
          >
            <!-- Sobre este lab -->
            <EfCard
              v-if="hasAbout"
              class="mb-5 space-y-5"
            >
              <h2 class="text-sm font-semibold text-ef-secondary">
                Sobre este lab
              </h2>

              <!-- Sinopse -->
              <div v-if="labInfo?.synopsis">
                <p class="text-sm text-ef-subdued leading-relaxed whitespace-pre-line">
                  {{ labInfo.synopsis }}
                </p>
              </div>

              <!-- O que e -->
              <div v-if="labInfo?.what_is">
                <p class="text-[10px] font-medium text-ef-hint uppercase tracking-wider font-mono mb-2">
                  O que é
                </p>
                <p class="text-sm text-ef-subdued leading-relaxed whitespace-pre-line">
                  {{ labInfo.what_is }}
                </p>
                <a
                  v-if="labInfo?.source_url"
                  :href="labInfo.source_url"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 mt-2 text-sm text-primary hover:underline"
                >
                  <UIcon
                    name="i-lucide-external-link"
                    class="w-3.5 h-3.5 shrink-0"
                  />
                  Site oficial do projeto
                </a>
              </div>

              <!-- Para quem -->
              <div v-if="labInfo?.who_for">
                <p class="text-[10px] font-medium text-ef-hint uppercase tracking-wider font-mono mb-2">
                  Para quem é
                </p>
                <p class="text-sm text-ef-subdued leading-relaxed whitespace-pre-line">
                  {{ labInfo.who_for }}
                </p>
              </div>

              <!-- Objetivos de aprendizado -->
              <div v-if="objectives.length">
                <p class="text-[10px] font-medium text-ef-hint uppercase tracking-wider font-mono mb-2">
                  Objetivos de aprendizado
                </p>
                <ul class="space-y-1.5">
                  <li
                    v-for="(obj, i) in objectives"
                    :key="`obj-${i}`"
                    class="flex items-start gap-2 text-sm text-ef-subdued leading-relaxed"
                  >
                    <UIcon
                      name="i-lucide-target"
                      class="w-3.5 h-3.5 text-ef-hint shrink-0 mt-1"
                    />
                    <span>{{ obj }}</span>
                  </li>
                </ul>
              </div>

              <!-- O que voce ganha -->
              <div v-if="labInfo?.gain?.length">
                <p class="text-[10px] font-medium text-ef-hint uppercase tracking-wider font-mono mb-2">
                  O que você ganha
                </p>
                <ul class="space-y-1.5">
                  <li
                    v-for="(item, i) in labInfo.gain"
                    :key="`gain-${i}`"
                    class="flex items-start gap-2 text-sm text-ef-subdued leading-relaxed"
                  >
                    <UIcon
                      name="i-lucide-check"
                      class="w-3.5 h-3.5 text-emerald-400/70 shrink-0 mt-1"
                    />
                    <span>{{ item }}</span>
                  </li>
                </ul>
              </div>

              <!-- Habilidades -->
              <div v-if="labInfo?.skills?.length">
                <p class="text-[10px] font-medium text-ef-hint uppercase tracking-wider font-mono mb-2">
                  Habilidades
                </p>
                <div class="flex flex-wrap items-center gap-1.5">
                  <EfChip
                    v-for="skill in labInfo.skills"
                    :key="`skill-${skill}`"
                  >
                    {{ skill }}
                  </EfChip>
                </div>
              </div>

              <!-- Historia -->
              <div v-if="story">
                <p class="text-[10px] font-medium text-ef-hint uppercase tracking-wider font-mono mb-2">
                  Contexto
                </p>
                <p class="text-sm text-ef-subdued leading-relaxed whitespace-pre-line italic">
                  {{ story }}
                </p>
              </div>

              <!-- Criador -->
              <div
                v-if="labInfo?.creator?.name"
                class="flex items-center gap-2 pt-1 text-xs text-ef-subdued"
              >
                <UIcon
                  name="i-lucide-user"
                  class="w-3.5 h-3.5"
                />
                <span>Criado por</span>
                <a
                  v-if="labInfo.creator.linkedin"
                  :href="labInfo.creator.linkedin"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="text-ef-secondary underline underline-offset-2 hover:text-white transition-colors"
                >{{ labInfo.creator.name }}</a>
                <span
                  v-else
                  class="text-ef-secondary"
                >{{ labInfo.creator.name }}</span>
              </div>
            </EfCard>
          </div>
        </div>

        <!-- Coluna lateral: ambiente -->
        <div class="lg:sticky lg:top-24">
          <!-- Session card -->
          <EfCard pad="none">
            <!-- Header -->
            <div class="px-5 py-3.5 border-b border-ef-primary flex items-center justify-between">
              <div class="flex items-center gap-3">
                <UIcon
                  name="i-lucide-terminal"
                  class="w-4 h-4 text-ef-hint"
                />
                <span class="text-sm font-medium text-ef-secondary">Ambiente</span>
                <EfStatusPill
                  v-if="session?.status === 'running'"
                  tone="success"
                  label="Ativo"
                  pulse
                />
                <EfStatusPill
                  v-else-if="loading || session?.status === 'provisioning'"
                  tone="pending"
                  label="Provisionando"
                  icon="i-lucide-loader-2"
                  spin
                />
              </div>
              <span
                v-if="session?.status === 'running'"
                class="text-xs font-mono tabular-nums"
                :class="isUrgent ? 'text-red-400' : 'text-ef-subdued'"
              >{{ timerDisplay }}</span>
            </div>

            <!-- Idle -->
            <div
              v-if="!session && !loading"
              class="p-6 text-center"
            >
              <p class="text-sm text-ef-subdued mb-5">
                Inicie o container para praticar. O ambiente ficara disponivel por 1 hora na sua rede VPN.
              </p>
              <button
                class="inline-flex items-center gap-2 px-6 py-2.5 rounded-md bg-emerald-500 text-sm font-semibold text-black hover:bg-emerald-400 transition-colors"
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
                      class="w-4 h-4 text-amber-400 animate-spin"
                    />
                    <div
                      v-else
                      class="w-1.5 h-1.5 rounded-full bg-ef-ghost"
                    />
                  </div>
                  <span
                    class="text-xs transition-colors"
                    :class="i <= currentStep ? 'text-ef-secondary' : 'text-ef-hint'"
                  >{{ step.label }}</span>
                </div>
              </div>
            </div>

            <!-- Running -->
            <div
              v-else-if="session?.status === 'running'"
              class="p-5"
            >
              <div class="space-y-3 mb-5">
                <!-- Target IP -->
                <EfEntryPoint
                  label="Target IP"
                  :copy-value="ipRevealed ? session.target_ip : undefined"
                >
                  <span v-if="ipRevealed">{{ session.target_ip }}</span>
                  <span
                    v-else
                    class="text-sm text-emerald-400/70"
                  >Visível em {{ ipRevealCountdown }}s</span>
                </EfEntryPoint>

                <!-- Ports -->
                <EfStatBox label="Portas expostas">
                  <span class="font-mono text-ef-primary">{{ session.template.exposed_ports.join(', ') }}</span>
                </EfStatBox>
              </div>

              <!-- Actions -->
              <div class="flex items-center gap-2">
                <button
                  class="flex items-center gap-2 px-4 py-2 rounded-md bg-ef-container border border-ef-primary text-xs font-medium text-ef-secondary hover:text-ef-primary hover:border-ef-emphasis transition-colors"
                  @click="extendLab"
                >
                  <UIcon
                    name="i-lucide-clock"
                    class="w-3.5 h-3.5"
                  />
                  + 1 hora
                </button>
                <button
                  class="flex items-center gap-2 px-4 py-2 rounded-md bg-red-500/10 border border-red-500/20 text-xs font-medium text-red-400 hover:border-red-500/30 transition-colors"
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
                    class="w-4 h-4 text-ef-hint"
                  />
                  <p class="text-sm text-ef-subdued">
                    Sessao expirada
                  </p>
                </div>
                <button
                  class="px-3 py-1.5 rounded-md bg-ef-container-hover border border-ef-primary text-xs font-medium text-ef-secondary hover:text-ef-primary hover:border-ef-emphasis transition-colors"
                  @click="session = null"
                >
                  Reiniciar
                </button>
              </div>
            </div>
          </EfCard>
        </div>
      </div>
    </div>
  </div>
</template>
