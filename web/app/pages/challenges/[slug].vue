<script setup lang="ts">
import type { ChallengeSession, SubmitResult } from '~/composables/useChallenges'

definePageMeta({ middleware: 'auth' })

const route = useRoute()
const { $api } = useApi()
const { difficultyMeta } = useDifficulty()
const { startChallenge, getChallengeSession, stopChallenge, submitFlag } = useChallenges()
const toast = useToast()

const slug = route.params.slug as string

interface ChallengeDetail {
  slug: string
  name: string
  category: string
  difficulty: string
  description: string | null
  is_free: boolean
  xp_reward: number | null
  total_solves: number | null
  image_url: string | null
  target_url: string | null
  tags: string[]
  technologies: string[]
  environment_available: boolean
  solved: boolean
}

const { data: challenge, status } = useAsyncData(
  `challenge-${slug}`,
  () => $api<ChallengeDetail>(`/v1/challenges/${slug}`).catch(() => null),
  { server: false }
)

const meta = computed(() => difficultyMeta(challenge.value?.difficulty))

// Ambiente
const session = ref<ChallengeSession | null>(null)
const starting = ref(false)
const stopping = ref(false)
const envUnavailable = ref(false)
const remainingSeconds = ref(0)

// Flag
const flagInput = ref('')
const submitting = ref(false)
const flagError = ref(false)
const solvedLocal = ref(false)

let pollTimer: ReturnType<typeof setInterval> | null = null
let expiryTimer: ReturnType<typeof setInterval> | null = null

const isSolved = computed(() => solvedLocal.value || challenge.value?.solved === true)
const showComingSoon = computed(() => !challenge.value?.environment_available || envUnavailable.value)

const timerDisplay = computed(() => {
  const h = Math.floor(remainingSeconds.value / 3600)
  const m = Math.floor((remainingSeconds.value % 3600) / 60)
  const s = remainingSeconds.value % 60
  return `${h}h ${String(m).padStart(2, '0')}min ${String(s).padStart(2, '0')}s`
})

const isUrgent = computed(() => remainingSeconds.value <= 300 && remainingSeconds.value > 0)

function stopPolling() {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
}

function stopExpiryTimer() {
  if (expiryTimer) {
    clearInterval(expiryTimer)
    expiryTimer = null
  }
}

function updateRemaining() {
  const exp = session.value?.expires_at
  if (!exp) return
  const diff = Math.max(0, Math.floor((new Date(exp).getTime() - Date.now()) / 1000))
  remainingSeconds.value = diff
  if (diff <= 0 && session.value) {
    session.value.status = 'expired'
    stopExpiryTimer()
  }
}

function startExpiryTimer() {
  stopExpiryTimer()
  updateRemaining()
  expiryTimer = setInterval(updateRemaining, 1000)
}

function applySessionState(s: ChallengeSession | null) {
  session.value = s
  if (s?.status === 'running') startExpiryTimer()
  else if (s?.status === 'provisioning') startPolling()
}

function startPolling() {
  stopPolling()
  pollTimer = setInterval(() => {
    getChallengeSession(slug)
      .then((s) => {
        session.value = s
        if (!s || s.status !== 'provisioning') stopPolling()
        if (s?.status === 'running') startExpiryTimer()
      })
      .catch(() => stopPolling())
  }, 3000)
}

function loadSession() {
  getChallengeSession(slug)
    .then(applySessionState)
    .catch(() => { /* best-effort: ambiente sem sessao ativa */ })
}

function handleStartError(e: unknown) {
  const err = e as { data?: { error?: { code?: string, message?: string } } }
  if (err.data?.error?.code === 'ENV_UNAVAILABLE') {
    envUnavailable.value = true
    return
  }
  toast.add({ title: err.data?.error?.message || 'Erro ao iniciar challenge', color: 'error' })
}

function start() {
  starting.value = true
  startChallenge(slug)
    .then(applySessionState)
    .catch(handleStartError)
    .finally(() => { starting.value = false })
}

function stop() {
  stopping.value = true
  stopChallenge(slug)
    .then(() => {
      session.value = null
      remainingSeconds.value = 0
      stopExpiryTimer()
      stopPolling()
      toast.add({ title: 'Ambiente encerrado', color: 'neutral' })
    })
    .catch((e: unknown) => {
      const err = e as { data?: { error?: { message?: string } } }
      toast.add({ title: err.data?.error?.message || 'Erro ao encerrar', color: 'error' })
    })
    .finally(() => { stopping.value = false })
}

function handleSubmitResult(res: SubmitResult) {
  if (res.correct && !res.already_solved) {
    solvedLocal.value = true
    flagInput.value = ''
    toast.add({ title: `Flag correta, +${res.xp_awarded} XP`, color: 'success' })
    return
  }
  if (res.already_solved) {
    solvedLocal.value = true
    toast.add({ title: 'Você já resolveu este challenge', color: 'neutral' })
    return
  }
  flagError.value = true
  toast.add({ title: 'Flag incorreta', color: 'error' })
}

function submit() {
  const flag = flagInput.value.trim()
  if (!flag || submitting.value) return
  submitting.value = true
  flagError.value = false
  submitFlag(slug, flag)
    .then(handleSubmitResult)
    .catch((e: unknown) => {
      const err = e as { data?: { error?: { message?: string } } }
      toast.add({ title: err.data?.error?.message || 'Erro ao enviar flag', color: 'error' })
    })
    .finally(() => { submitting.value = false })
}

const hydrated = ref(false)
watch(challenge, (c) => {
  if (c && !hydrated.value) {
    hydrated.value = true
    if (c.environment_available) loadSession()
  }
}, { immediate: true })

onUnmounted(() => {
  stopPolling()
  stopExpiryTimer()
})

useHead(() => ({ title: `${challenge.value?.name || 'Challenge'} - Effront Academy` }))
</script>

<template>
  <div class="py-16 px-6 ef-page-glow">
    <!-- Loading -->
    <div
      v-if="status === 'pending'"
      class="flex items-center justify-center py-24"
    >
      <UIcon
        name="i-lucide-loader-2"
        class="w-6 h-6 animate-spin text-ef-hint"
      />
    </div>

    <!-- Nao encontrado -->
    <div
      v-else-if="!challenge"
      class="max-w-3xl mx-auto"
    >
      <EfEmptyState
        icon="i-lucide-flag-off"
        title="Challenge não encontrado"
        description="Este challenge não existe ou ainda não foi publicado."
      >
        <template #action>
          <NuxtLink
            to="/challenges"
            class="inline-flex items-center gap-2 px-4 py-2 rounded-md bg-ef-container border border-ef-emphasis text-xs font-medium text-ef-secondary hover:text-ef-primary hover:bg-ef-container-hover transition-colors"
          >
            <UIcon
              name="i-lucide-arrow-left"
              class="w-3.5 h-3.5"
            />
            Voltar para challenges
          </NuxtLink>
        </template>
      </EfEmptyState>
    </div>

    <!-- Conteudo -->
    <div
      v-else
      class="max-w-6xl mx-auto"
    >
      <!-- Breadcrumb -->
      <div class="flex items-center gap-2 text-xs text-ef-subdued mb-8">
        <NuxtLink
          to="/challenges"
          class="hover:text-ef-secondary transition-colors"
        >
          Challenges
        </NuxtLink>
        <span>/</span>
        <span class="text-ef-secondary">{{ challenge.name }}</span>
      </div>

      <!-- Header -->
      <div class="flex items-start gap-4 mb-8">
        <div class="w-14 h-14 rounded-xl bg-ef-container-inset border border-ef-secondary flex items-center justify-center shrink-0 overflow-hidden">
          <UIcon
            name="i-lucide-flag"
            class="w-7 h-7"
            :class="meta.text"
          />
        </div>
        <div class="min-w-0">
          <h1 class="text-xl font-bold tracking-tight text-ef-primary">
            {{ challenge.name }}
          </h1>
          <div class="flex flex-wrap items-center gap-2 mt-2">
            <DifficultyBadge :difficulty="challenge.difficulty" />
            <span
              v-if="challenge.category"
              class="text-[10px] font-medium px-1.5 py-0.5 rounded bg-ef-container border border-ef-secondary text-ef-subdued"
            >{{ challenge.category }}</span>
            <span
              v-if="challenge.is_free"
              class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md bg-emerald-500/10 text-emerald-400 border border-emerald-500/20"
            >Grátis</span>
            <span
              v-if="challenge.xp_reward"
              class="flex items-center gap-1 text-[10px] font-bold text-amber-300"
            >
              <UIcon
                name="i-lucide-zap"
                class="w-3 h-3"
              />
              +{{ challenge.xp_reward }} XP
            </span>
            <EfStatusPill
              v-if="isSolved"
              tone="success"
              label="Resolvido"
              icon="i-lucide-check"
            />
          </div>
        </div>
      </div>

      <div class="grid lg:grid-cols-[1fr_340px] gap-6 items-start">
        <!-- Coluna principal -->
        <div class="min-w-0">
          <!-- Descricao -->
          <div
            v-if="challenge.description"
            class="ef-card ef-card-line p-5 mb-5"
          >
            <p class="text-sm text-ef-subdued leading-relaxed whitespace-pre-line">
              {{ challenge.description }}
            </p>
            <div
              v-if="challenge.total_solves"
              class="flex items-center gap-1.5 mt-4 text-xs text-ef-hint"
            >
              <UIcon
                name="i-lucide-flag"
                class="w-3.5 h-3.5"
              />
              <span class="tabular-nums">{{ challenge.total_solves }} resolveram</span>
            </div>
          </div>

          <!-- Tags e tecnologias -->
          <div
            v-if="challenge.technologies?.length || challenge.tags?.length"
            class="flex flex-wrap items-center gap-1.5"
          >
            <EfChip
              v-for="tech in challenge.technologies"
              :key="`tech-${tech}`"
              mono
            >
              {{ tech }}
            </EfChip>
            <EfChip
              v-for="tag in challenge.tags"
              :key="`tag-${tag}`"
            >
              {{ tag }}
            </EfChip>
          </div>
        </div>

        <!-- Coluna lateral -->
        <div class="lg:sticky lg:top-24 space-y-5">
          <!-- Ambiente -->
          <div class="ef-card ef-card-line overflow-hidden">
            <div class="px-5 py-3.5 border-b border-ef-secondary flex items-center justify-between">
              <div class="flex items-center gap-3">
                <UIcon
                  name="i-lucide-globe"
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
                  v-else-if="starting || session?.status === 'provisioning'"
                  tone="pending"
                  label="Provisionando"
                  icon="i-lucide-loader-2"
                  spin
                />
                <span
                  v-else-if="showComingSoon"
                  class="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-ef-container border border-ef-secondary"
                >
                  <span class="w-1.5 h-1.5 rounded-full bg-ef-hint" />
                  <span class="text-[10px] font-semibold text-ef-subdued uppercase tracking-wider">Em breve</span>
                </span>
              </div>
              <span
                v-if="session?.status === 'running'"
                class="text-xs font-mono tabular-nums"
                :class="isUrgent ? 'text-red-400' : 'text-ef-subdued'"
              >{{ timerDisplay }}</span>
            </div>

            <!-- Em breve (feature flag off ou 503) -->
            <div
              v-if="showComingSoon"
              class="p-6 text-center"
            >
              <div class="w-12 h-12 rounded-xl bg-ef-container border border-ef-secondary flex items-center justify-center mx-auto mb-4">
                <UIcon
                  name="i-lucide-container"
                  class="w-6 h-6 text-ef-hint"
                />
              </div>
              <p class="text-sm text-ef-subdued max-w-sm mx-auto leading-relaxed">
                Cada challenge sobe um ambiente isolado e efêmero, acessível por uma URL dedicada, sem VPN. Estamos finalizando o provisionamento sob demanda, em breve você inicia o alvo e envia a flag direto por aqui.
              </p>
            </div>

            <!-- Idle -->
            <div
              v-else-if="!session"
              class="p-6 text-center"
            >
              <p class="text-sm text-ef-subdued mb-5">
                Inicie o ambiente para praticar. O alvo fica acessível por uma URL dedicada enquanto a sessão estiver ativa.
              </p>
              <button
                class="inline-flex items-center gap-2 px-6 py-2.5 rounded-md bg-emerald-500 text-sm font-semibold text-black hover:bg-emerald-400 transition-colors disabled:opacity-60"
                :disabled="starting"
                @click="start"
              >
                <UIcon
                  :name="starting ? 'i-lucide-loader-2' : 'i-lucide-play'"
                  class="w-4 h-4"
                  :class="{ 'animate-spin': starting }"
                />
                Iniciar challenge
              </button>
            </div>

            <!-- Provisionando -->
            <div
              v-else-if="session.status === 'provisioning'"
              class="p-6 flex items-center gap-3"
            >
              <UIcon
                name="i-lucide-loader-2"
                class="w-4 h-4 text-amber-400 animate-spin shrink-0"
              />
              <span class="text-sm text-ef-subdued">Provisionando ambiente...</span>
            </div>

            <!-- Rodando -->
            <div
              v-else-if="session.status === 'running'"
              class="p-5"
            >
              <EfEntryPoint
                label="URL do ambiente"
                :copy-value="session.url ?? undefined"
                class="mb-4"
              >
                <a
                  v-if="session.url"
                  :href="session.url"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="text-emerald-400 hover:text-emerald-300 transition-colors break-all"
                >{{ session.url }}</a>
                <span
                  v-else
                  class="text-ef-hint"
                >-</span>
              </EfEntryPoint>

              <button
                class="flex items-center gap-2 px-4 py-2 rounded-md bg-red-500/10 border border-red-500/20 text-xs font-medium text-red-400 hover:border-red-500/30 transition-colors disabled:opacity-60"
                :disabled="stopping"
                @click="stop"
              >
                <UIcon
                  :name="stopping ? 'i-lucide-loader-2' : 'i-lucide-square'"
                  class="w-3.5 h-3.5"
                  :class="{ 'animate-spin': stopping }"
                />
                Encerrar
              </button>
            </div>

            <!-- Expirado -->
            <div
              v-else-if="session.status === 'expired'"
              class="p-5 flex items-center justify-between"
            >
              <div class="flex items-center gap-3">
                <UIcon
                  name="i-lucide-clock"
                  class="w-4 h-4 text-ef-hint"
                />
                <p class="text-sm text-ef-subdued">
                  Sessão expirada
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

          <!-- Submissao de flag -->
          <div class="ef-card ef-card-line overflow-hidden">
            <div class="px-5 py-3.5 border-b border-ef-secondary flex items-center gap-3">
              <UIcon
                name="i-lucide-flag"
                class="w-4 h-4 text-ef-hint"
              />
              <span class="text-sm font-medium text-ef-secondary">Flag</span>
              <EfStatusPill
                v-if="isSolved"
                tone="success"
                label="Resolvido"
                icon="i-lucide-check"
              />
            </div>

            <!-- Resolvido -->
            <div
              v-if="isSolved"
              class="p-6 text-center"
            >
              <div class="w-12 h-12 rounded-xl bg-emerald-500/10 border border-emerald-500/20 flex items-center justify-center mx-auto mb-3">
                <UIcon
                  name="i-lucide-check"
                  class="w-6 h-6 text-emerald-400"
                />
              </div>
              <p class="text-sm text-ef-subdued">
                Você resolveu este challenge.
              </p>
            </div>

            <!-- Input -->
            <div
              v-else
              class="p-5"
            >
              <form
                class="space-y-3"
                @submit.prevent="submit"
              >
                <input
                  v-model="flagInput"
                  type="text"
                  placeholder="EFFRONT{...}"
                  spellcheck="false"
                  autocomplete="off"
                  class="w-full px-3 py-2.5 rounded-md bg-ef-container-inset border font-mono text-sm text-ef-primary placeholder:text-ef-hint focus:outline-none transition-colors"
                  :class="flagError
                    ? 'border-red-500/40 ef-flag-shake'
                    : 'border-ef-secondary focus:border-ef-emphasis'"
                  @input="flagError = false"
                >
                <button
                  type="submit"
                  class="w-full flex items-center justify-center gap-2 px-4 py-2.5 rounded-md bg-emerald-500 text-sm font-semibold text-black hover:bg-emerald-400 transition-colors disabled:opacity-60"
                  :disabled="submitting || !flagInput.trim()"
                >
                  <UIcon
                    :name="submitting ? 'i-lucide-loader-2' : 'i-lucide-send'"
                    class="w-4 h-4"
                    :class="{ 'animate-spin': submitting }"
                  />
                  Enviar flag
                </button>
              </form>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
@keyframes ef-flag-shake {
  0%, 100% { transform: translateX(0); }
  25% { transform: translateX(-3px); }
  75% { transform: translateX(3px); }
}

.ef-flag-shake {
  animation: ef-flag-shake 0.25s ease-in-out 2;
}
</style>
