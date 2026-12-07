<script setup lang="ts">
const { $api } = useApi()
const { isLoggedIn } = useAuth()

const serverError = ref(false)

const { data: paths } = await useAsyncData('all-paths', () =>
  $api<Array<{
    hashid: string
    title: string
    slug: string
    description: string
    difficulty: string
    estimated_hours: number
    status: string
    lessons?: Array<{ hashid: string, title: string, slug: string, access_level: string, duration_minutes: number | null, xp: number | null }>
  }>>('/v1/learning_paths').catch((e: unknown) => {
    const err = e as { status?: number, statusCode?: number }
    const status = err?.status || err?.statusCode || 0
    if (status >= 500 || status === 0) {
      serverError.value = true
    }
    return []
  })
)

const expandedSlug = ref<string | null>(null)

const router = useRouter()

function handlePathClick(slug: string) {
  if (isLoggedIn.value) {
    router.push(`/trilhas/${slug}`)
  } else {
    expandedSlug.value = expandedSlug.value === slug ? null : slug
  }
}

const difficultyFilter = ref<'all' | 'beginner' | 'intermediate' | 'advanced'>('all')

const filteredPaths = computed(() => {
  if (!paths.value) return []
  if (difficultyFilter.value === 'all') return paths.value
  return paths.value.filter(p => p.difficulty === difficultyFilter.value)
})

const pathImages: Record<string, string> = {
  'fundamentos-ti-seguranca': '/images/vulnerability-assessment.webp',
  'seguranca-ofensiva-essencial': '/images/attack-surface-mapping.webp',
  'do-zero-ao-pentest': '/images/web-api-pentesting.webp',
  'pentest-web': '/images/threat-hunting-detection.webp',
  'red-team-fundamentals': '/images/reverse-engineering.webp',
  'criptografia-tls-pqc': '/images/crypto-tls-pqc.webp'
}

const pathAccents: Record<string, string> = {
  'fundamentos-ti-seguranca': 'from-green-500/30 to-emerald-500/10',
  'seguranca-ofensiva-essencial': 'from-cyan-500/30 to-blue-500/10',
  'do-zero-ao-pentest': 'from-blue-500/30 to-purple-500/10',
  'pentest-web': 'from-orange-500/30 to-red-500/10',
  'red-team-fundamentals': 'from-red-500/30 to-pink-500/10',
  'criptografia-tls-pqc': 'from-violet-500/30 to-purple-500/10'
}

const pathAccentBorder: Record<string, string> = {
  'fundamentos-ti-seguranca': 'border-green-500/20',
  'seguranca-ofensiva-essencial': 'border-cyan-500/20',
  'do-zero-ao-pentest': 'border-blue-500/20',
  'pentest-web': 'border-orange-500/20',
  'red-team-fundamentals': 'border-red-500/20',
  'criptografia-tls-pqc': 'border-violet-500/20'
}

interface DifficultyStyle { label: string, color: string, bg: string }

const difficultyConfig: Record<string, DifficultyStyle> = {
  beginner: { label: 'Iniciante', color: 'text-green-400', bg: 'bg-green-500/10 border-green-500/20' },
  intermediate: { label: 'Intermediário', color: 'text-yellow-400', bg: 'bg-yellow-500/10 border-yellow-500/20' },
  advanced: { label: 'Avançado', color: 'text-red-400', bg: 'bg-red-500/10 border-red-500/20' }
}

function dc(difficulty: string): DifficultyStyle {
  return difficultyConfig[difficulty] ?? difficultyConfig.beginner!
}

const filters = [
  { key: 'all' as const, label: 'Todas' },
  { key: 'beginner' as const, label: 'Iniciante' },
  { key: 'intermediate' as const, label: 'Intermediário' },
  { key: 'advanced' as const, label: 'Avançado' }
]
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Hero -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <div class="absolute inset-0 bg-gradient-to-br from-white/[0.02] via-transparent to-transparent" />
      <div class="relative max-w-6xl mx-auto px-6 pt-12 pb-10">
        <div class="flex items-start justify-between flex-wrap gap-6">
          <div>
            <div class="ef-kicker mb-3">
              Trilhas de aprendizado
            </div>
            <h1
              class="text-4xl font-extrabold tracking-tight text-white mb-3"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Escolha seu caminho
            </h1>
            <p class="text-base text-white/50 max-w-lg leading-relaxed">
              Percursos estruturados do básico ao avançado. Cada trilha tem
              objetivos claros, laboratórios práticos e certificado ao final.
            </p>
          </div>
          <div
            class="flex items-center gap-6 mt-2"
            style="font-family: 'JetBrains Mono', monospace;"
          >
            <div class="text-center">
              <p class="text-2xl font-bold text-white tabular-nums">
                {{ paths?.length || 0 }}
              </p>
              <p class="text-[10px] font-medium tracking-widest uppercase text-white/35">
                Trilhas
              </p>
            </div>
            <div class="w-px h-10 bg-white/[0.08]" />
            <div class="text-center">
              <p class="text-2xl font-bold text-white tabular-nums">
                {{ paths?.reduce((s, p) => s + p.estimated_hours, 0) || 0 }}h
              </p>
              <p class="text-[10px] font-medium tracking-widest uppercase text-white/35">
                Conteúdo
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div class="max-w-6xl mx-auto px-6 py-8">
      <!-- Server error banner -->
      <div
        v-if="serverError"
        class="mb-6 p-4 rounded-lg border border-red-500/20 bg-red-500/5 flex items-center gap-3"
      >
        <UIcon
          name="i-lucide-wifi-off"
          class="w-5 h-5 text-red-400 shrink-0"
        />
        <p class="text-sm text-red-300">
          Servidor indisponível, tente novamente em instantes
        </p>
      </div>

      <!-- Filters -->
      <div class="flex items-center gap-2 mb-8">
        <button
          v-for="f in filters"
          :key="f.key"
          class="px-4 py-2 rounded-lg text-xs font-bold tracking-wider uppercase transition-all duration-200"
          :class="difficultyFilter === f.key
            ? 'bg-white text-black'
            : 'bg-white/[0.03] text-white/40 border border-white/[0.08] hover:border-white/[0.14] hover:text-white/60'"
          @click="difficultyFilter = f.key"
        >
          {{ f.label }}
        </button>
      </div>

      <!-- Path list -->
      <div
        v-if="filteredPaths.length"
        class="flex flex-col gap-4"
      >
        <div
          v-for="path in filteredPaths"
          :key="path.hashid"
          class="ef-card ef-card-line overflow-hidden transition-all duration-300"
          :class="expandedSlug === path.slug ? (pathAccentBorder[path.slug] || 'border-white/[0.14]') : ''"
        >
          <!-- Clickable header -->
          <button
            class="w-full flex items-center gap-5 p-5 text-left group"
            @click="handlePathClick(path.slug)"
          >
            <!-- Image thumbnail -->
            <div class="w-16 h-16 rounded-lg overflow-hidden shrink-0 border border-white/[0.08]">
              <img
                v-if="pathImages[path.slug]"
                :src="pathImages[path.slug]"
                :alt="path.title"
                class="w-full h-full object-cover"
              >
              <div
                v-else
                class="w-full h-full bg-gradient-to-br"
                :class="pathAccents[path.slug] || 'from-white/5 to-white/[0.02]'"
              />
            </div>

            <!-- Info -->
            <div class="flex-1 min-w-0">
              <div class="flex items-center gap-3 mb-1">
                <h3
                  class="text-lg font-bold text-white group-hover:text-white/90 transition-colors"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ path.title }}
                </h3>
                <span
                  class="inline-flex items-center px-2 py-0.5 rounded-md border text-[9px] font-bold tracking-wider uppercase"
                  :class="dc(path.difficulty).bg"
                >
                  <span :class="dc(path.difficulty).color">{{ dc(path.difficulty).label }}</span>
                </span>
              </div>
              <p class="text-sm text-white/40 line-clamp-1">
                {{ path.description }}
              </p>
            </div>

            <!-- Meta -->
            <div
              class="hidden sm:flex items-center gap-4 shrink-0"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              <span class="text-[11px] text-white/30 tabular-nums">{{ path.estimated_hours }}h</span>
            </div>

            <!-- Chevron (guests only - logged in users navigate directly) -->
            <UIcon
              v-if="!isLoggedIn"
              name="i-lucide-chevron-down"
              class="w-5 h-5 text-white/20 shrink-0 transition-transform duration-300"
              :class="expandedSlug === path.slug ? 'rotate-180' : ''"
            />
            <UIcon
              v-else
              name="i-lucide-arrow-right"
              class="w-4 h-4 text-white/20 shrink-0 group-hover:text-white/40 transition-colors"
            />
          </button>

          <!-- Expanded content (guests only) -->
          <Transition name="expand">
            <div
              v-if="!isLoggedIn && expandedSlug === path.slug"
              class="border-t border-white/[0.06]"
            >
              <div class="p-6">
                <p class="text-sm text-white/50 leading-relaxed mb-6 max-w-2xl">
                  {{ path.description }}
                </p>

                <!-- Stats row -->
                <div
                  class="flex items-center gap-6 mb-6 flex-wrap"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  <div class="flex items-center gap-1.5">
                    <UIcon
                      name="i-lucide-clock"
                      class="w-3.5 h-3.5 text-white/25"
                    />
                    <span class="text-[11px] text-white/40 tabular-nums">{{ path.estimated_hours }}h estimadas</span>
                  </div>
                  <div class="flex items-center gap-1.5">
                    <UIcon
                      name="i-lucide-graduation-cap"
                      class="w-3.5 h-3.5 text-white/25"
                    />
                    <span class="text-[11px] text-white/40">Certificado ao concluir</span>
                  </div>
                  <div class="flex items-center gap-1.5">
                    <UIcon
                      name="i-lucide-book-open"
                      class="w-3.5 h-3.5 text-white/25"
                    />
                    <span class="text-[11px] text-white/40 tabular-nums">{{ path.lessons?.length || 0 }} aulas</span>
                  </div>
                </div>

                <!-- Lesson preview list -->
                <div
                  v-if="path.lessons?.length"
                  class="space-y-1 mb-6"
                >
                  <div
                    v-for="(lesson, i) in path.lessons.slice(0, 6)"
                    :key="lesson.hashid"
                    class="flex items-center gap-3 px-3 py-2.5 rounded-lg bg-white/[0.02] border border-white/[0.04]"
                  >
                    <span
                      class="text-[10px] font-bold text-white/20 tabular-nums w-5 text-right shrink-0"
                      style="font-family: 'JetBrains Mono', monospace;"
                    >{{ String(i + 1).padStart(2, '0') }}</span>
                    <span class="text-sm text-white/60 truncate flex-1">{{ lesson.title }}</span>
                    <span
                      v-if="lesson.duration_minutes"
                      class="text-[10px] text-white/20 tabular-nums shrink-0"
                    >{{ lesson.duration_minutes }}min</span>
                    <span
                      v-if="lesson.access_level === 'free'"
                      class="text-[8px] font-bold tracking-wider uppercase px-1.5 py-0.5 rounded bg-green-500/10 text-green-400 border border-green-500/15 shrink-0"
                    >Grátis</span>
                  </div>
                  <p
                    v-if="(path.lessons?.length || 0) > 6"
                    class="text-[10px] text-white/20 pl-3 pt-1"
                  >
                    + {{ (path.lessons?.length || 0) - 6 }} aulas
                  </p>
                </div>

                <!-- CTA -->
                <div class="flex items-center gap-3">
                  <NuxtLink
                    v-if="isLoggedIn"
                    :to="`/trilhas/${path.slug}`"
                    class="inline-flex items-center gap-2 px-6 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_20px_rgba(255,255,255,0.15)]"
                  >
                    <UIcon
                      name="i-lucide-play"
                      class="w-4 h-4"
                    />
                    Acessar trilha
                  </NuxtLink>
                  <NuxtLink
                    v-else
                    to="/register"
                    class="inline-flex items-center gap-2 px-6 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_20px_rgba(255,255,255,0.15)]"
                  >
                    <UIcon
                      name="i-lucide-play"
                      class="w-4 h-4"
                    />
                    Criar conta para acessar
                  </NuxtLink>
                </div>
              </div>
            </div>
          </Transition>
        </div>
      </div>

      <!-- Empty state -->
      <div
        v-else
        class="border border-dashed border-white/[0.08] rounded-xl p-12 text-center"
      >
        <UIcon
          name="i-lucide-search-x"
          class="w-10 h-10 text-white/15 mx-auto mb-4"
        />
        <p class="text-sm text-white/42">
          Nenhuma trilha encontrada com esse filtro.
        </p>
      </div>
    </div>
  </div>
</template>

<style scoped>
.expand-enter-active,
.expand-leave-active {
  transition: all 0.3s ease;
  overflow: hidden;
}
.expand-enter-from,
.expand-leave-to {
  max-height: 0;
  opacity: 0;
}
.expand-enter-to,
.expand-leave-from {
  max-height: 800px;
  opacity: 1;
}
</style>
