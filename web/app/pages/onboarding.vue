<script setup lang="ts">
definePageMeta({
  layout: 'onboarding',
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const { user, updateMe } = useAuth()
const { $api } = useApi()
const toast = useToast()

// --- Step management ---

const totalSteps = 4
const stepLabels = ['Perfil', 'Interesses', 'Trilha', 'Pronto']

const currentStep = computed(() => {
  const s = Number(route.query.step) || 1
  return Math.min(Math.max(s, 1), totalSteps)
})

function goToStep(step: number) {
  router.replace({ query: { step: String(step) } })
}

// --- Step 1: Profile ---

const profileName = ref(user.value?.name || '')
const profileUsername = ref(user.value?.username || '')
const profileBio = ref('')
const profileSaving = ref(false)
const profileError = ref('')

async function saveProfile() {
  profileError.value = ''
  profileSaving.value = true
  try {
    const payload: Record<string, unknown> = {
      name: profileName.value.trim()
    }
    if (profileUsername.value.trim()) {
      payload.username = profileUsername.value.trim()
    }
    if (profileBio.value.trim()) {
      payload.bio = profileBio.value.trim()
    }
    await updateMe(payload)
    goToStep(2)
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string, details?: string[] } } }
    profileError.value = err?.data?.error?.details?.join(', ')
      || err?.data?.error?.message
      || 'Erro ao salvar perfil'
    toast.add({ title: profileError.value, color: 'error' })
  } finally {
    profileSaving.value = false
  }
}

// --- Step 2: Interests ---

interface InterestOption {
  key: string
  label: string
  icon: string
  description: string
}

const interests = ref<string[]>([])

const interestOptions: InterestOption[] = [
  { key: 'fundamentos', label: 'Fundamentos', icon: 'i-lucide-book-open', description: 'Bases de TI e segurança' },
  { key: 'redes', label: 'Redes', icon: 'i-lucide-network', description: 'Protocolos e infraestrutura' },
  { key: 'web-hacking', label: 'Web Hacking', icon: 'i-lucide-globe', description: 'Vulnerabilidades web' },
  { key: 'criptografia', label: 'Criptografia', icon: 'i-lucide-lock', description: 'Cifras, TLS e PKI' },
  { key: 'forense', label: 'Forense Digital', icon: 'i-lucide-search', description: 'Análise e investigação' },
  { key: 'red-team', label: 'Red Team', icon: 'i-lucide-target', description: 'Simulação de ataques' }
]

function toggleInterest(key: string) {
  const idx = interests.value.indexOf(key)
  if (idx >= 0) {
    interests.value.splice(idx, 1)
  } else {
    interests.value.push(key)
  }
}

function isInterestSelected(key: string): boolean {
  return interests.value.includes(key)
}

// --- Step 3: Learning Paths ---

interface LearningPath {
  hashid: string
  title: string
  slug: string
  description: string
  difficulty: string
  estimated_hours: number
  lessons?: Array<{ hashid: string }>
}

const allPaths = ref<LearningPath[]>([])
const pathsLoading = ref(false)
const pathsError = ref('')
const enrollingSlug = ref<string | null>(null)
const enrolledSlugs = ref<Set<string>>(new Set())

const interestToPathMap: Record<string, string[]> = {
  'fundamentos': ['fundamentos-ti-seguranca'],
  'redes': ['fundamentos-ti-seguranca', 'seguranca-ofensiva-essencial'],
  'web-hacking': ['pentest-web', 'do-zero-ao-pentest'],
  'criptografia': ['criptografia-tls-pqc'],
  'forense': ['seguranca-ofensiva-essencial'],
  'red-team': ['red-team-fundamentals', 'do-zero-ao-pentest']
}

const difficultyConfig: Record<string, { label: string, color: string, bg: string }> = {
  beginner: { label: 'Iniciante', color: 'text-green-400', bg: 'bg-green-500/10 border-green-500/20' },
  intermediate: { label: 'Intermediário', color: 'text-yellow-400', bg: 'bg-yellow-500/10 border-yellow-500/20' },
  advanced: { label: 'Avançado', color: 'text-red-400', bg: 'bg-red-500/10 border-red-500/20' }
}

function getDifficulty(level: string) {
  return difficultyConfig[level] ?? difficultyConfig.beginner!
}

const recommendedPaths = computed(() => {
  if (!allPaths.value.length) return []
  if (!interests.value.length) return allPaths.value.slice(0, 3)

  const scores = new Map<string, number>()
  for (const interest of interests.value) {
    const slugs = interestToPathMap[interest] || []
    for (const slug of slugs) {
      scores.set(slug, (scores.get(slug) || 0) + 1)
    }
  }

  return [...allPaths.value]
    .filter(p => (scores.get(p.slug) || 0) > 0)
    .sort((a, b) => (scores.get(b.slug) || 0) - (scores.get(a.slug) || 0))
    .slice(0, 3)
})

async function fetchPaths() {
  pathsLoading.value = true
  pathsError.value = ''
  try {
    const [pathsResult, enrollmentsResult] = await Promise.all([
      $api<LearningPath[]>('/v1/learning_paths'),
      $api<Array<{ learning_path: { slug: string } }>>('/v1/enrollments')
        .catch(() => [] as Array<{ learning_path: { slug: string } }>)
    ])
    allPaths.value = pathsResult
    const enrolled = new Set(enrolledSlugs.value)
    for (const enrollment of enrollmentsResult) {
      enrolled.add(enrollment.learning_path.slug)
    }
    enrolledSlugs.value = enrolled
  } catch {
    pathsError.value = 'Erro ao carregar trilhas disponíveis'
  } finally {
    pathsLoading.value = false
  }
}

async function enrollInPath(slug: string) {
  enrollingSlug.value = slug
  try {
    await $api(`/v1/learning_paths/${slug}/enroll`, { method: 'POST' })
    enrolledSlugs.value = new Set([...enrolledSlugs.value, slug])
  } catch (e: unknown) {
    const err = e as { status?: number, statusCode?: number, data?: { error?: { message?: string } } }
    const status = err?.status || err?.statusCode || 0
    const message = err?.data?.error?.message?.toLowerCase() || ''
    if (status === 409 || message.includes('already') || message.includes('enrolled')) {
      enrolledSlugs.value = new Set([...enrolledSlugs.value, slug])
    } else {
      toast.add({ title: 'Erro ao se inscrever na trilha', color: 'error' })
    }
  } finally {
    enrollingSlug.value = null
  }
}

watch(currentStep, (step) => {
  if (step === 3 && !allPaths.value.length) {
    fetchPaths()
  }
}, { immediate: true })

// --- Step 4: Summary ---

const setupSummary = computed(() => {
  const items: Array<{ icon: string, text: string }> = []
  if (user.value?.name) {
    items.push({ icon: 'i-lucide-user', text: `Perfil configurado como ${user.value.name}` })
  }
  if (user.value?.username) {
    items.push({ icon: 'i-lucide-at-sign', text: `Username: @${user.value.username}` })
  }
  if (interests.value.length) {
    const labels = interests.value.map(k => interestOptions.find(o => o.key === k)?.label || k)
    items.push({ icon: 'i-lucide-heart', text: `Interesses: ${labels.join(', ')}` })
  }
  if (enrolledSlugs.value.size) {
    const names = [...enrolledSlugs.value].map((slug) => {
      const path = allPaths.value.find(p => p.slug === slug)
      return path?.title || slug
    })
    items.push({ icon: 'i-lucide-route', text: `Inscrito em: ${names.join(', ')}` })
  }
  return items
})
</script>

<template>
  <div>
    <!-- Progress indicator -->
    <div class="mb-8">
      <div class="flex items-center justify-between mb-2.5">
        <span class="text-[11px] font-medium text-white/40">
          Passo {{ currentStep }} de {{ totalSteps }}
        </span>
        <span class="text-[11px] font-medium text-white/25">
          {{ stepLabels[currentStep - 1] }}
        </span>
      </div>
      <div class="flex gap-1.5">
        <div
          v-for="i in totalSteps"
          :key="i"
          class="flex-1 h-1 rounded-full transition-all duration-500"
          :class="i <= currentStep ? 'bg-white/40' : 'bg-white/[0.06]'"
        />
      </div>
    </div>

    <!-- Step content with transition -->
    <Transition
      name="step"
      mode="out-in"
    >
      <!-- Step 1: Profile -->
      <div
        v-if="currentStep === 1"
        key="step-1"
      >
        <div class="mb-6">
          <h1
            class="text-2xl font-extrabold tracking-tight text-white mb-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Configure seu perfil
          </h1>
          <p class="text-sm text-white/40">
            Essas informações serão visíveis para outros alunos na plataforma
          </p>
        </div>

        <div
          v-if="profileError"
          class="mb-4 p-3 rounded-lg border border-red-500/20 bg-red-500/5 text-sm text-red-300"
        >
          {{ profileError }}
        </div>

        <form
          class="flex flex-col gap-4"
          @submit.prevent="saveProfile"
        >
          <div>
            <label
              for="onb-name"
              class="block text-xs font-bold text-white/50 mb-2"
            >Nome</label>
            <input
              id="onb-name"
              v-model="profileName"
              type="text"
              placeholder="Seu nome completo"
              required
              autocomplete="name"
              class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
            >
          </div>

          <div>
            <label
              for="onb-username"
              class="block text-xs font-bold text-white/50 mb-2"
            >Username</label>
            <input
              id="onb-username"
              v-model="profileUsername"
              type="text"
              placeholder="ex: hacker42"
              autocomplete="username"
              class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
            >
            <p class="text-[10px] text-white/20 mt-1.5">
              Usado no seu perfil público e ranking
            </p>
          </div>

          <div>
            <label
              for="onb-bio"
              class="block text-xs font-bold text-white/50 mb-2"
            >
              Bio
              <span class="font-normal text-white/25">(opcional)</span>
            </label>
            <textarea
              id="onb-bio"
              v-model="profileBio"
              rows="3"
              placeholder="Fale um pouco sobre você..."
              class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all resize-none"
            />
          </div>

          <div class="flex justify-end mt-2">
            <button
              type="submit"
              :disabled="profileSaving || !profileName.trim()"
              class="inline-flex items-center gap-2 px-6 py-2.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <span
                v-if="profileSaving"
                class="flex items-center gap-2"
              >
                <UIcon
                  name="i-lucide-loader-2"
                  class="w-4 h-4 animate-spin"
                />
                Salvando...
              </span>
              <span
                v-else
                class="flex items-center gap-2"
              >
                Próximo
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-4 h-4"
                />
              </span>
            </button>
          </div>
        </form>
      </div>

      <!-- Step 2: Interests -->
      <div
        v-else-if="currentStep === 2"
        key="step-2"
      >
        <div class="mb-6">
          <h1
            class="text-2xl font-extrabold tracking-tight text-white mb-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Áreas de interesse
          </h1>
          <p class="text-sm text-white/40">
            Selecione as áreas que mais te interessam para recomendarmos trilhas relevantes
          </p>
        </div>

        <div class="grid grid-cols-2 gap-3 mb-8">
          <button
            v-for="option in interestOptions"
            :key="option.key"
            type="button"
            class="relative flex flex-col items-center gap-3 p-5 rounded-xl border transition-all duration-200 text-center"
            :class="isInterestSelected(option.key)
              ? 'bg-white/[0.08] border-white/[0.2]'
              : 'bg-white/[0.02] border-white/[0.06] hover:border-white/[0.12] hover:bg-white/[0.04]'"
            @click="toggleInterest(option.key)"
          >
            <div
              v-if="isInterestSelected(option.key)"
              class="absolute top-2.5 right-2.5 w-5 h-5 rounded-full bg-white/20 flex items-center justify-center"
            >
              <UIcon
                name="i-lucide-check"
                class="w-3 h-3 text-white"
              />
            </div>

            <div
              class="w-10 h-10 rounded-lg flex items-center justify-center transition-colors"
              :class="isInterestSelected(option.key) ? 'bg-white/[0.12]' : 'bg-white/[0.04]'"
            >
              <UIcon
                :name="option.icon"
                class="w-5 h-5 transition-colors"
                :class="isInterestSelected(option.key) ? 'text-white/80' : 'text-white/35'"
              />
            </div>
            <div>
              <p
                class="text-sm font-bold transition-colors"
                :class="isInterestSelected(option.key) ? 'text-white' : 'text-white/60'"
              >
                {{ option.label }}
              </p>
              <p class="text-[10px] text-white/25 mt-0.5">
                {{ option.description }}
              </p>
            </div>
          </button>
        </div>

        <div class="flex items-center justify-between">
          <button
            type="button"
            class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg text-sm font-medium text-white/40 hover:text-white/70 hover:bg-white/[0.04] transition-all"
            @click="goToStep(1)"
          >
            <UIcon
              name="i-lucide-arrow-left"
              class="w-4 h-4"
            />
            Voltar
          </button>
          <button
            type="button"
            class="inline-flex items-center gap-2 px-6 py-2.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90"
            @click="goToStep(3)"
          >
            Próximo
            <UIcon
              name="i-lucide-arrow-right"
              class="w-4 h-4"
            />
          </button>
        </div>
      </div>

      <!-- Step 3: Learning Paths -->
      <div
        v-else-if="currentStep === 3"
        key="step-3"
      >
        <div class="mb-6">
          <h1
            class="text-2xl font-extrabold tracking-tight text-white mb-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Escolha uma trilha
          </h1>
          <p class="text-sm text-white/40">
            {{ interests.length
              ? 'Com base nos seus interesses, recomendamos estas trilhas'
              : 'Inscreva-se em uma trilha para começar sua jornada' }}
          </p>
        </div>

        <!-- Loading -->
        <div
          v-if="pathsLoading"
          class="flex items-center justify-center py-12"
        >
          <UIcon
            name="i-lucide-loader-2"
            class="w-6 h-6 animate-spin text-white/20"
          />
        </div>

        <!-- Error -->
        <div
          v-else-if="pathsError"
          class="mb-6 p-4 rounded-lg border border-red-500/20 bg-red-500/5 text-sm text-red-300"
        >
          {{ pathsError }}
          <button
            type="button"
            class="ml-2 underline hover:no-underline"
            @click="fetchPaths"
          >
            Tentar novamente
          </button>
        </div>

        <!-- Paths list -->
        <template v-else>
          <div
            v-if="recommendedPaths.length"
            class="space-y-3 mb-8"
          >
            <div
              v-for="path in recommendedPaths"
              :key="path.hashid"
              class="ef-card p-5"
            >
              <div class="flex items-start justify-between mb-2">
                <div>
                  <h3
                    class="text-base font-bold text-white mb-1.5"
                    style="font-family: 'Bricolage Grotesque', sans-serif;"
                  >
                    {{ path.title }}
                  </h3>
                  <span
                    class="inline-flex items-center px-2 py-0.5 rounded-md border text-[9px] font-bold tracking-wider uppercase"
                    :class="getDifficulty(path.difficulty).bg"
                  >
                    <span :class="getDifficulty(path.difficulty).color">
                      {{ getDifficulty(path.difficulty).label }}
                    </span>
                  </span>
                </div>
              </div>

              <p class="text-sm text-white/40 mb-4 line-clamp-2">
                {{ path.description }}
              </p>

              <div class="flex items-center gap-4 mb-4">
                <span class="text-[11px] text-white/30 flex items-center gap-1.5">
                  <UIcon
                    name="i-lucide-book-open"
                    class="w-3.5 h-3.5"
                  />
                  {{ path.lessons?.length || 0 }} aulas
                </span>
                <span class="text-[11px] text-white/30 flex items-center gap-1.5">
                  <UIcon
                    name="i-lucide-clock"
                    class="w-3.5 h-3.5"
                  />
                  {{ path.estimated_hours }}h
                </span>
              </div>

              <button
                v-if="!enrolledSlugs.has(path.slug)"
                type="button"
                :disabled="enrollingSlug === path.slug"
                class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-white text-black font-bold text-xs transition-all duration-200 hover:bg-white/90 disabled:opacity-50"
                @click="enrollInPath(path.slug)"
              >
                <template v-if="enrollingSlug === path.slug">
                  <UIcon
                    name="i-lucide-loader-2"
                    class="w-3.5 h-3.5 animate-spin"
                  />
                  Inscrevendo...
                </template>
                <template v-else>
                  <UIcon
                    name="i-lucide-plus"
                    class="w-3.5 h-3.5"
                  />
                  Inscrever-se
                </template>
              </button>
              <div
                v-else
                class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-green-500/10 border border-green-500/20 text-xs font-bold text-green-400"
              >
                <UIcon
                  name="i-lucide-check"
                  class="w-3.5 h-3.5"
                />
                Inscrito
              </div>
            </div>
          </div>

          <!-- Empty state -->
          <div
            v-else
            class="text-center py-8 mb-8"
          >
            <UIcon
              name="i-lucide-route"
              class="w-8 h-8 text-white/15 mx-auto mb-3"
            />
            <p class="text-sm text-white/30">
              Nenhuma trilha disponível no momento
            </p>
          </div>
        </template>

        <div class="flex items-center justify-between">
          <button
            type="button"
            class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg text-sm font-medium text-white/40 hover:text-white/70 hover:bg-white/[0.04] transition-all"
            @click="goToStep(2)"
          >
            <UIcon
              name="i-lucide-arrow-left"
              class="w-4 h-4"
            />
            Voltar
          </button>
          <button
            type="button"
            class="inline-flex items-center gap-2 px-6 py-2.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90"
            @click="goToStep(4)"
          >
            Concluir
            <UIcon
              name="i-lucide-check"
              class="w-4 h-4"
            />
          </button>
        </div>
      </div>

      <!-- Step 4: Done -->
      <div
        v-else
        key="step-4"
      >
        <div class="text-center py-8">
          <div class="w-16 h-16 rounded-2xl bg-green-500/10 border border-green-500/20 flex items-center justify-center mx-auto mb-6">
            <UIcon
              name="i-lucide-check-circle"
              class="w-8 h-8 text-green-400"
            />
          </div>

          <h1
            class="text-2xl font-extrabold tracking-tight text-white mb-2"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Tudo pronto!
          </h1>
          <p class="text-sm text-white/40 mb-8">
            Sua jornada começa agora, bons estudos e boa sorte nos labs
          </p>

          <div
            v-if="setupSummary.length"
            class="mb-8 space-y-2 text-left"
          >
            <div
              v-for="(item, i) in setupSummary"
              :key="i"
              class="flex items-center gap-3 p-3 rounded-lg bg-white/[0.03] border border-white/[0.06]"
            >
              <UIcon
                :name="item.icon"
                class="w-4 h-4 text-white/30 shrink-0"
              />
              <span class="text-sm text-white/60">{{ item.text }}</span>
            </div>
          </div>

          <button
            type="button"
            class="inline-flex items-center gap-2 px-8 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.1)]"
            @click="navigateTo('/dashboard')"
          >
            <UIcon
              name="i-lucide-layout-dashboard"
              class="w-4 h-4"
            />
            Ir para o dashboard
          </button>
        </div>
      </div>
    </Transition>
  </div>
</template>

<style scoped>
.step-enter-active,
.step-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}
.step-enter-from {
  opacity: 0;
  transform: translateY(8px);
}
.step-leave-to {
  opacity: 0;
  transform: translateY(-8px);
}
</style>
