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
  status: 'provisioning' | 'running' | 'stopped' | 'error'
  started_at: string
  expires_at: string
  server_region: string
}

const { data: template } = await useAsyncData(`lab-template-${templateId}`, async () => {
  const res = await $api<{ templates: LabTemplate[] }>('/v1/labs/templates')
  return res.templates.find(t => t.id === templateId) || null
})

if (!template.value) {
  throw createError({ statusCode: 404, message: 'Lab não encontrado' })
}

const session = ref<LabSession | null>(null)
const loading = ref(false)
const stopping = ref(false)

async function loadActiveSession() {
  try {
    const res = await $api<{ sessions: LabSession[] }>('/v1/labs/sessions/active')
    session.value = res.sessions.find(s => s.template.id === templateId) || null
  } catch { /* best-effort */ }
}

await loadActiveSession()

let pollTimer: ReturnType<typeof setInterval> | null = null

function startPolling() {
  stopPolling()
  pollTimer = setInterval(async () => {
    if (!session.value) {
      stopPolling()
      return
    }
    try {
      const res = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value.id}`)
      session.value = res.session
      if (res.session.status === 'running') stopPolling()
      if (res.session.status === 'stopped' || res.session.status === 'error') {
        stopPolling()
        session.value = null
      }
    } catch { stopPolling() }
  }, 3000)
}

function stopPolling() {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
}

if (session.value?.status === 'provisioning') startPolling()

onUnmounted(() => stopPolling())

async function startLab() {
  loading.value = true
  try {
    const res = await $api<{ session: LabSession }>('/v1/labs/sessions', {
      method: 'POST',
      body: { template_id: templateId }
    })
    session.value = res.session
    if (res.session.status === 'provisioning') startPolling()
    toast.add({ title: 'Lab iniciando', description: 'O container está sendo provisionado', color: 'info' })
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    toast.add({ title: 'Erro', description: err?.data?.error?.message || 'Não foi possível iniciar o lab', color: 'error' })
  } finally {
    loading.value = false
  }
}

async function stopLab() {
  if (!session.value) return
  stopping.value = true
  try {
    await $api(`/v1/labs/sessions/${session.value.id}`, { method: 'DELETE' })
    session.value = null
    toast.add({ title: 'Lab encerrado', color: 'success' })
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    toast.add({ title: 'Erro', description: err?.data?.error?.message || 'Não foi possível encerrar', color: 'error' })
  } finally {
    stopping.value = false
  }
}

async function extendLab() {
  if (!session.value) return
  try {
    const res = await $api<{ session: LabSession }>(`/v1/labs/sessions/${session.value.id}/extend`, { method: 'POST' })
    session.value = res.session
    toast.add({ title: 'Tempo estendido', description: '+1 hora adicionada', color: 'success' })
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    toast.add({ title: 'Erro', description: err?.data?.error?.message || 'Não foi possível estender', color: 'error' })
  }
}

const difficultyConfig: Record<string, { label: string, color: string, bg: string, border: string }> = {
  beginner: { label: 'Iniciante', color: 'text-emerald-400', bg: 'bg-emerald-500/10', border: 'border-emerald-500/20' },
  intermediate: { label: 'Intermediário', color: 'text-orange-400', bg: 'bg-orange-500/10', border: 'border-orange-500/20' },
  advanced: { label: 'Avançado', color: 'text-red-400', bg: 'bg-red-500/10', border: 'border-red-500/20' }
}

const timeRemaining = computed(() => {
  if (!session.value?.expires_at) return ''
  const diff = new Date(session.value.expires_at).getTime() - Date.now()
  if (diff <= 0) return 'Expirado'
  const mins = Math.floor(diff / 60000)
  if (mins >= 60) return `${Math.floor(mins / 60)}h ${mins % 60}min`
  return `${mins}min`
})
</script>

<template>
  <div
    v-if="template"
    class="py-16 px-6 ef-page-glow"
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
      <div class="flex items-start justify-between mb-8">
        <div>
          <div class="flex items-center gap-3 mb-2">
            <div class="w-12 h-12 rounded-xl bg-white/[0.04] border border-white/[0.06] flex items-center justify-center">
              <UIcon
                name="i-lucide-server"
                class="w-6 h-6 text-white/30"
              />
            </div>
            <div>
              <h1 class="text-xl font-bold tracking-tight text-white">
                {{ template.name }}
              </h1>
              <span
                v-if="difficultyConfig[template.difficulty]"
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border"
                :class="[difficultyConfig[template.difficulty]!.color, difficultyConfig[template.difficulty]!.bg, difficultyConfig[template.difficulty]!.border]"
              >{{ difficultyConfig[template.difficulty]!.label }}</span>
            </div>
          </div>
        </div>
      </div>

      <!-- Description -->
      <div class="ef-card p-6 mb-6">
        <p class="text-sm text-white/50 leading-relaxed">
          {{ template.description }}
        </p>
        <div class="flex items-center gap-6 mt-4 text-xs text-white/30">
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
          <div
            v-if="template.category"
            class="flex items-center gap-1.5"
          >
            <UIcon
              name="i-lucide-tag"
              class="w-3.5 h-3.5"
            />
            <span>{{ template.category }}</span>
          </div>
        </div>
      </div>

      <!-- Active session -->
      <div
        v-if="session"
        class="ef-card ef-card-line p-6 mb-6"
      >
        <div class="flex items-center justify-between mb-4">
          <div class="flex items-center gap-2">
            <span
              class="w-2 h-2 rounded-full"
              :class="session.status === 'running' ? 'bg-emerald-400 animate-pulse' : 'bg-yellow-400 animate-pulse'"
            />
            <span class="text-sm font-bold text-white">
              {{ session.status === 'provisioning' ? 'Provisionando...' : 'Lab ativo' }}
            </span>
          </div>
          <span
            v-if="session.status === 'running'"
            class="text-xs text-white/30"
          >{{ timeRemaining }}</span>
        </div>

        <div
          v-if="session.status === 'running'"
          class="grid grid-cols-2 gap-4 mb-4"
        >
          <div class="rounded-lg bg-white/[0.03] border border-white/[0.06] p-4">
            <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
              IP do alvo
            </p>
            <p
              class="text-sm font-mono text-white"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              {{ session.target_ip }}
            </p>
          </div>
          <div class="rounded-lg bg-white/[0.03] border border-white/[0.06] p-4">
            <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
              Portas expostas
            </p>
            <p
              class="text-sm font-mono text-white"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              {{ session.template.exposed_ports.join(', ') }}
            </p>
          </div>
        </div>

        <div
          v-if="session.status === 'provisioning'"
          class="flex items-center gap-3 p-4 rounded-lg bg-white/[0.02] border border-white/[0.04] mb-4"
        >
          <UIcon
            name="i-lucide-loader-2"
            class="w-4 h-4 animate-spin text-white/30"
          />
          <p class="text-xs text-white/40">
            Container sendo provisionado, isso pode levar alguns segundos...
          </p>
        </div>

        <div class="flex items-center gap-3">
          <UButton
            v-if="session.status === 'running'"
            label="Estender tempo"
            icon="i-lucide-clock"
            color="neutral"
            variant="soft"
            size="sm"
            @click="extendLab"
          />
          <UButton
            label="Encerrar lab"
            icon="i-lucide-square"
            color="error"
            variant="soft"
            size="sm"
            :loading="stopping"
            @click="stopLab"
          />
        </div>
      </div>

      <!-- Start button -->
      <div
        v-else
        class="ef-card p-6 text-center"
      >
        <p class="text-sm text-white/40 mb-4">
          Inicie o container para praticar. O lab ficará disponível por 1 hora na sua rede VPN.
        </p>
        <UButton
          label="Iniciar lab"
          icon="i-lucide-play"
          color="neutral"
          variant="solid"
          size="lg"
          :loading="loading"
          @click="startLab"
        />
      </div>
    </div>
  </div>
</template>
