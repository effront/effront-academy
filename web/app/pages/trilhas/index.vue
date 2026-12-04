<script setup lang="ts">
const { $api } = useApi()
const { isLoggedIn } = useAuth()

const { data: paths } = await useAsyncData('all-paths', () =>
  $api<Array<{
    hashid: string
    title: string
    slug: string
    description: string
    difficulty: string
    estimated_hours: number
    status: string
  }>>('/v1/learning_paths')
)

const enrolledSlugs = ref<Set<string>>(new Set())

if (isLoggedIn.value) {
  try {
    const enrollments = await $api<Array<{ learning_path: { slug: string } }>>('/v1/enrollments')
    enrolledSlugs.value = new Set(enrollments.map(e => e.learning_path.slug))
  } catch { /* enrollment check is best-effort */ }
}

const difficultyFilter = ref<'all' | 'beginner' | 'intermediate' | 'advanced'>('all')

const filteredPaths = computed(() => {
  if (!paths.value) return []
  if (difficultyFilter.value === 'all') return paths.value
  return paths.value.filter(p => p.difficulty === difficultyFilter.value)
})

const pathImages: Record<string, string> = {
  'fundamentos-ti-seguranca': '/images/vulnerability-assessment.png',
  'seguranca-ofensiva-essencial': '/images/attack-surface-mapping.png',
  'do-zero-ao-pentest': '/images/web-api-pentesting.png',
  'pentest-web': '/images/threat-hunting-detection.png',
  'red-team-fundamentals': '/images/reverse-engineering.png'
}

const pathAccents: Record<string, string> = {
  'fundamentos-ti-seguranca': 'from-green-500/30 to-emerald-500/10',
  'seguranca-ofensiva-essencial': 'from-cyan-500/30 to-blue-500/10',
  'do-zero-ao-pentest': 'from-blue-500/30 to-purple-500/10',
  'pentest-web': 'from-orange-500/30 to-red-500/10',
  'red-team-fundamentals': 'from-red-500/30 to-pink-500/10'
}

const pathAccentBorder: Record<string, string> = {
  'fundamentos-ti-seguranca': 'hover:border-green-500/20',
  'seguranca-ofensiva-essencial': 'hover:border-cyan-500/20',
  'do-zero-ao-pentest': 'hover:border-blue-500/20',
  'pentest-web': 'hover:border-orange-500/20',
  'red-team-fundamentals': 'hover:border-red-500/20'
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
            <h1
              class="text-4xl font-extrabold tracking-tight text-white mb-3"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Trilhas de Aprendizado
            </h1>
            <p class="text-base text-white/50 max-w-lg leading-relaxed">
              Percursos estruturados do básico ao avançado. Cada trilha tem
              objetivos claros, laboratórios práticos e certificado ao final.
            </p>
          </div>
          <div class="flex items-center gap-6 mt-2">
            <div class="text-center">
              <p class="text-2xl font-extrabold text-white tabular-nums">
                {{ paths?.length || 0 }}
              </p>
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/30">
                Trilhas
              </p>
            </div>
            <div class="w-px h-10 bg-[#1a1a1a]" />
            <div class="text-center">
              <p class="text-2xl font-extrabold text-white tabular-nums">
                {{ paths?.reduce((s, p) => s + p.estimated_hours, 0) || 0 }}h
              </p>
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/30">
                Conteúdo
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>

    <div class="max-w-6xl mx-auto px-6 py-8">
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

      <!-- Path cards -->
      <div
        v-if="filteredPaths.length"
        class="grid gap-5 md:grid-cols-2 lg:grid-cols-3"
      >
        <NuxtLink
          v-for="path in filteredPaths"
          :key="path.hashid"
          :to="`/trilhas/${path.slug}`"
          class="group relative block ef-card ef-card-line overflow-hidden"
          :class="pathAccentBorder[path.slug] || 'hover:border-white/[0.14]'"
        >
          <!-- Image header -->
          <div class="relative h-36 overflow-hidden">
            <img
              v-if="pathImages[path.slug]"
              :src="pathImages[path.slug]"
              :alt="path.title"
              class="w-full h-full object-cover transition-transform duration-500 group-hover:scale-105"
            >
            <div
              v-else
              class="w-full h-full bg-gradient-to-br"
              :class="pathAccents[path.slug] || 'from-white/5 to-white/[0.02]'"
            />
            <div class="absolute inset-0 bg-gradient-to-t from-[#0a0a0a] via-[#0a0a0a]/60 to-transparent" />
            <div
              class="absolute inset-0 bg-gradient-to-br opacity-60"
              :class="pathAccents[path.slug] || 'from-white/5 to-transparent'"
            />

            <!-- Enrolled badge -->
            <div
              v-if="enrolledSlugs.has(path.slug)"
              class="absolute top-3 right-3 flex items-center gap-1 px-2 py-1 rounded-md bg-black/60 backdrop-blur-sm border border-green-500/25"
            >
              <div class="w-1.5 h-1.5 rounded-full bg-green-400 animate-pulse" />
              <span class="text-[9px] font-bold tracking-wider uppercase text-green-400">Matriculado</span>
            </div>

            <!-- Difficulty badge floating -->
            <div class="absolute bottom-3 left-4">
              <span
                class="inline-flex items-center px-2 py-0.5 rounded-md border text-[9px] font-bold tracking-wider uppercase backdrop-blur-sm bg-black/40"
                :class="dc(path.difficulty).bg"
              >
                <span :class="dc(path.difficulty).color">
                  {{ dc(path.difficulty).label }}
                </span>
              </span>
            </div>
          </div>

          <!-- Content -->
          <div class="p-5">
            <h3
              class="text-lg font-bold text-white mb-2 group-hover:text-white/90 transition-colors"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ path.title }}
            </h3>

            <p
              v-if="path.description"
              class="text-sm text-white/40 leading-relaxed line-clamp-2 mb-5"
            >
              {{ path.description }}
            </p>

            <!-- Stats -->
            <div class="flex items-center gap-4 pt-4 border-t border-white/[0.08]">
              <div class="flex items-center gap-1.5">
                <UIcon
                  name="i-lucide-clock"
                  class="w-3.5 h-3.5 text-white/20"
                />
                <span class="text-xs text-white/35 tabular-nums">{{ path.estimated_hours }}h</span>
              </div>
              <div class="flex items-center gap-1.5">
                <UIcon
                  name="i-lucide-graduation-cap"
                  class="w-3.5 h-3.5 text-white/20"
                />
                <span class="text-xs text-white/35">Certificado</span>
              </div>
              <div class="ml-auto">
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-4 h-4 text-white/15 group-hover:text-white/40 transition-all duration-300 group-hover:translate-x-0.5"
                />
              </div>
            </div>
          </div>
        </NuxtLink>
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
