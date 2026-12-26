<script setup lang="ts">
import { computed, ref } from 'vue'

definePageMeta({ middleware: 'auth' })

const route = useRoute()
const { $api } = useApi()
const { isLoggedIn } = useAuth()
const toast = useToast()

const slug = route.params.slug as string

interface Lesson {
  hashid: string
  title: string
  slug: string
  access_level: string
  duration_minutes: number | null
  xp: number | null
  course_module_id?: string | null
}

interface GroupLesson {
  hashid: string
  slug: string
  title: string
  duration_minutes: number | null
  xp: number | null
  access_level: string
  required: boolean
}

interface PathGroup {
  phase: string | null
  group_title: string | null
  group_description: string | null
  lessons: GroupLesson[]
}

interface LearningPath {
  hashid: string
  title: string
  slug: string
  description: string
  difficulty: string
  estimated_hours: number
  lessons: Lesson[]
  groups: PathGroup[]
}

interface PathProgress {
  total: number
  completed: number
  percentage: number
  lessons: Array<{ lesson_id: string, lesson_title: string, status: string, completed_at: string | null }>
}

const { data: path } = await useAsyncData(`path-${slug}`, () =>
  $api<LearningPath>(`/v1/learning_paths/${slug}`)
)

if (!path.value) {
  throw createError({ statusCode: 404, message: 'Trilha não encontrada' })
}

const enrolling = ref(false)
const enrolled = ref(false)
const progress = ref<PathProgress | null>(null)

if (isLoggedIn.value) {
  try {
    const userEnrollments = await $api<Array<{ learning_path: { slug: string, hashid: string } }>>('/v1/enrollments')
    const match = userEnrollments.find(e => e.learning_path.slug === slug)
    if (match) {
      enrolled.value = true
      try {
        progress.value = await $api<PathProgress>(`/v1/learning_paths/${slug}/progress`)
      } catch { /* progress loading is best-effort */ }
    }
  } catch { /* enrollment check is best-effort */ }
}

async function refreshProgress() {
  if (!isLoggedIn.value || !enrolled.value) return
  try {
    progress.value = await $api<PathProgress>(`/v1/learning_paths/${slug}/progress`)
  } catch { /* best-effort */ }
}

onActivated(refreshProgress)

onMounted(() => {
  if (import.meta.client) refreshProgress()
})

async function enroll() {
  if (!isLoggedIn.value) {
    navigateTo(`/login?redirect=/trilhas/${slug}`)
    return
  }
  enrolling.value = true
  try {
    await $api(`/v1/learning_paths/${slug}/enroll`, { method: 'POST' })
    enrolled.value = true
    toast.add({ title: 'Matriculado com sucesso!', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    const msg = err?.data?.error?.message || 'Erro ao matricular'
    toast.add({ title: msg, color: 'error' })
  } finally {
    enrolling.value = false
  }
}

const completedSet = computed(() => {
  if (!progress.value?.lessons) return new Set<string>()
  return new Set(progress.value.lessons.filter(l => l.status === 'completed').map(l => l.lesson_id))
})

const nextLesson = computed(() => {
  if (!path.value?.lessons) return null
  if (!enrolled.value) return path.value.lessons[0] || null
  const incomplete = path.value.lessons.find(l => !completedSet.value.has(l.hashid))
  return incomplete || null
})

const totalXp = computed(() =>
  (path.value?.lessons || []).reduce((sum, l) => sum + (l.xp || 0), 0)
)

const totalDuration = computed(() =>
  (path.value?.lessons || []).reduce((sum, l) => sum + (l.duration_minutes || 0), 0)
)

const hasMultipleAccessLevels = computed(() => {
  const levels = new Set((path.value?.lessons || []).map(l => l.access_level))
  return levels.size > 1
})

const filter = ref<'all' | 'todo' | 'done'>('all')

const filteredLessons = computed(() => {
  const lessons = path.value?.lessons || []
  if (filter.value === 'todo') return lessons.filter(l => !completedSet.value.has(l.hashid))
  if (filter.value === 'done') return lessons.filter(l => completedSet.value.has(l.hashid))
  return lessons
})

const matchesFilter = (hashid: string) => {
  if (filter.value === 'todo') return !completedSet.value.has(hashid)
  if (filter.value === 'done') return completedSet.value.has(hashid)
  return true
}

// Mesma lista, agrupada pelos grupos da trilha (ex.: bloco "Nivelamento"
// opcional). Numeracao continua entre grupos; grupos vazios apos o filtro somem.
const filteredGroups = computed(() => {
  let n = 0
  const groups: Array<{
    title: string | null
    description: string | null
    optional: boolean
    lessons: Array<GroupLesson & { n: number }>
  }> = []

  for (const group of path.value?.groups || []) {
    const lessons = group.lessons
      .filter(l => matchesFilter(l.hashid))
      .map((l) => {
        n += 1
        return { ...l, n }
      })
    if (!lessons.length) continue
    groups.push({
      title: group.group_title,
      description: group.group_description,
      optional: group.lessons.length > 0 && group.lessons.every(l => l.required === false),
      lessons
    })
  }
  return groups
})

interface DifficultyStyle { label: string, color: string, bg: string, ring: string }

const difficultyConfig: { [k: string]: DifficultyStyle, beginner: DifficultyStyle } = {
  beginner: { label: 'Iniciante', color: 'text-green-400', bg: 'bg-green-500/10 border-green-500/20', ring: '#22c55e' },
  intermediate: { label: 'Intermediário', color: 'text-yellow-400', bg: 'bg-yellow-500/10 border-yellow-500/20', ring: '#eab308' },
  advanced: { label: 'Avançado', color: 'text-red-400', bg: 'bg-red-500/10 border-red-500/20', ring: '#ef4444' }
}

const pathImages: Record<string, string> = {
  'fundamentos-ti-seguranca': '/images/vulnerability-assessment.webp',
  'seguranca-ofensiva-essencial': '/images/attack-surface-mapping.webp',
  'do-zero-ao-pentest': '/images/web-api-pentesting.webp',
  'pentest-web': '/images/threat-hunting-detection.webp',
  'red-team-fundamentals': '/images/reverse-engineering.webp',
  'criptografia-tls-pqc': '/images/crypto-tls-pqc.webp',
  'blue-team-dfir': '/images/blue-team-dfir.webp'
}

const pathAccentGradient: Record<string, string> = {
  'fundamentos-ti-seguranca': 'from-green-500/20',
  'seguranca-ofensiva-essencial': 'from-cyan-500/20',
  'do-zero-ao-pentest': 'from-blue-500/20',
  'pentest-web': 'from-orange-500/20',
  'red-team-fundamentals': 'from-red-500/20',
  'criptografia-tls-pqc': 'from-violet-500/20',
  'blue-team-dfir': 'from-sky-500/20'
}

const dc = computed((): DifficultyStyle => difficultyConfig[path.value?.difficulty || ''] ?? difficultyConfig.beginner)
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Hero banner -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <!-- Background image -->
      <img
        v-if="pathImages[slug]"
        :src="pathImages[slug]"
        :alt="path?.title"
        class="absolute inset-0 w-full h-full object-cover opacity-15"
      >
      <div class="absolute inset-0 bg-gradient-to-b from-black/40 via-black/80 to-black" />
      <div
        class="absolute inset-0 bg-gradient-to-br opacity-50"
        :class="pathAccentGradient[slug] || 'from-white/5'"
      />

      <div class="relative max-w-6xl mx-auto px-6 pt-10 pb-8">
        <!-- Breadcrumb -->
        <nav class="flex items-center gap-2 text-xs text-white/30 mb-8">
          <NuxtLink
            to="/trilhas"
            class="hover:text-white/60 transition-colors flex items-center gap-1"
          >
            <UIcon
              name="i-lucide-layout-grid"
              class="w-3 h-3"
            />
            Trilhas
          </NuxtLink>
          <UIcon
            name="i-lucide-chevron-right"
            class="w-3 h-3 text-white/15"
          />
          <span class="text-white/50">{{ path?.title }}</span>
        </nav>

        <div class="flex items-start gap-6 flex-wrap">
          <!-- Thumbnail -->
          <div class="w-16 h-16 rounded-xl overflow-hidden shrink-0 border border-white/10">
            <img
              v-if="pathImages[slug]"
              :src="pathImages[slug]"
              :alt="path?.title"
              class="w-full h-full object-cover"
            >
            <div
              v-else
              class="w-full h-full bg-white/10 flex items-center justify-center"
            >
              <UIcon
                name="i-lucide-book-open"
                class="w-8 h-8 text-white/40"
              />
            </div>
          </div>

          <!-- Title area -->
          <div class="flex-1 min-w-0">
            <div class="flex items-center gap-3 mb-2 flex-wrap">
              <h1
                class="text-3xl font-extrabold tracking-tight text-white"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ path?.title }}
              </h1>
              <DifficultyStars :difficulty="path?.difficulty || 'beginner'" />
            </div>

            <p
              v-if="path?.description"
              class="text-sm text-white/45 leading-relaxed max-w-2xl mb-5 whitespace-pre-line"
            >
              {{ path.description }}
            </p>

            <!-- Stats row -->
            <div class="flex items-center gap-6 flex-wrap">
              <div class="flex items-center gap-2">
                <UIcon
                  name="i-lucide-book-open"
                  class="w-4 h-4 text-white/25"
                />
                <span class="text-sm text-white/50"><strong class="text-white font-bold">{{ path?.lessons?.length || 0 }}</strong> aulas</span>
              </div>
              <div
                v-if="totalDuration"
                class="flex items-center gap-2"
              >
                <UIcon
                  name="i-lucide-clock"
                  class="w-4 h-4 text-white/25"
                />
                <span class="text-sm text-white/50"><strong class="text-white font-bold">{{ totalDuration }}</strong> min</span>
              </div>
              <div
                v-if="totalXp"
                class="flex items-center gap-2"
              >
                <XpIcon class="h-5 text-white/25" />
                <span class="text-sm text-white/50"><strong class="text-white font-bold">{{ totalXp }}</strong> XP</span>
              </div>
              <div
                v-if="path?.estimated_hours"
                class="flex items-center gap-2"
              >
                <UIcon
                  name="i-lucide-calendar"
                  class="w-4 h-4 text-white/25"
                />
                <span class="text-sm text-white/50"><strong class="text-white font-bold">{{ path.estimated_hours }}h</strong> estimadas</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Progress bar (enrolled) -->
        <div
          v-if="enrolled && progress"
          class="mt-8 privacy-sensitive"
        >
          <div class="flex items-center justify-between mb-2">
            <span class="text-xs font-bold text-white/40">Progresso da trilha</span>
            <span class="text-xs font-extrabold text-white tabular-nums">{{ progress.percentage }}%</span>
          </div>
          <div class="w-full bg-white/[0.06] rounded-full h-2.5 overflow-hidden">
            <div
              class="h-full rounded-full transition-all duration-700 ease-out"
              :style="{ width: `${progress.percentage}%`, background: `linear-gradient(90deg, ${dc.ring}, white)` }"
            />
          </div>
          <div class="flex items-center justify-between mt-2">
            <span class="text-[10px] text-white/25 tabular-nums">
              {{ progress.completed }} de {{ progress.total }} aulas concluídas
            </span>
            <span
              v-if="progress.percentage === 100"
              class="text-[10px] font-bold text-green-400 tracking-widest uppercase flex items-center gap-1"
            >
              <UIcon
                name="i-lucide-check-circle"
                class="w-3 h-3"
              />
              Concluída
            </span>
          </div>
        </div>

        <!-- CTA Banner -->
        <div
          v-if="!enrolled"
          class="mt-8 relative overflow-hidden rounded-xl"
        >
          <!-- Background layers -->
          <div
            class="absolute inset-0"
            style="background: linear-gradient(135deg, rgba(255,255,255,0.06) 0%, rgba(255,255,255,0.02) 50%, rgba(255,255,255,0.04) 100%);"
          />
          <div
            class="absolute inset-0"
            style="background: radial-gradient(circle 400px at 90% 50%, rgba(255,255,255,0.05) 0%, transparent 70%);"
          />
          <div class="absolute inset-0 border border-white/[0.08] rounded-xl pointer-events-none" />

          <div class="relative px-8 py-7 flex items-center justify-between gap-6 flex-wrap">
            <div class="flex-1 min-w-[280px]">
              <h3
                class="text-lg font-extrabold text-white mb-1.5"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                Comece esta trilha e <span class="text-white/60">domine {{ path?.title }}</span>
              </h3>
              <p class="text-sm text-white/35 leading-relaxed max-w-lg">
                {{ path?.lessons?.length || 0 }} aulas práticas com laboratório, {{ totalXp || 0 }} XP para ganhar e certificado ao concluir.
              </p>
            </div>
            <div class="flex items-center gap-3">
              <button
                class="group inline-flex items-center gap-2 px-7 py-3.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_30px_rgba(255,255,255,0.15)] hover:-translate-y-0.5 disabled:opacity-50 disabled:hover:translate-y-0"
                :disabled="enrolling"
                @click="enroll"
              >
                <span
                  v-if="enrolling"
                  class="flex items-center gap-2"
                >
                  <UIcon
                    name="i-lucide-loader-2"
                    class="w-4 h-4 animate-spin"
                  />
                  Matriculando...
                </span>
                <span
                  v-else
                  class="flex items-center gap-2"
                >
                  <UIcon
                    name="i-lucide-play"
                    class="w-4 h-4"
                  />
                  Iniciar trilha
                </span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Content -->
    <div class="max-w-6xl mx-auto px-6 py-8">
      <div class="grid lg:grid-cols-3 gap-8">
        <!-- Main: lesson list (2/3) -->
        <div class="lg:col-span-2">
          <!-- Not enrolled: show teaser -->
          <div
            v-if="!enrolled"
            class="rounded-xl border border-dashed border-white/[0.08] p-10 text-center"
          >
            <UIcon
              name="i-lucide-lock"
              class="w-10 h-10 text-white/15 mx-auto mb-4"
            />
            <h3
              class="text-lg font-bold text-white mb-2"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Inicie a trilha para ver as aulas
            </h3>
            <p class="text-sm text-white/35 mb-6 max-w-md mx-auto">
              Clique em "Iniciar trilha" para desbloquear o conteúdo completo com {{ path?.lessons?.length || 0 }} aulas e acompanhar seu progresso.
            </p>
            <button
              class="inline-flex items-center gap-2 px-7 py-3.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_30px_rgba(255,255,255,0.15)]"
              :disabled="enrolling"
              @click="enroll"
            >
              <UIcon
                name="i-lucide-play"
                class="w-4 h-4"
              />
              {{ enrolling ? 'Matriculando...' : 'Iniciar trilha' }}
            </button>
          </div>

          <!-- Enrolled: show lessons -->
          <template v-else>
            <!-- Filter tabs + count -->
            <div class="flex items-center justify-between mb-6">
              <div
                v-if="enrolled"
                class="flex items-center gap-1.5"
              >
                <button
                  v-for="tab in [{ key: 'all', label: 'Todas', icon: 'i-lucide-list' }, { key: 'todo', label: 'A fazer', icon: 'i-lucide-circle-dot' }, { key: 'done', label: 'Concluídas', icon: 'i-lucide-check-circle' }]"
                  :key="tab.key"
                  class="flex items-center gap-1.5 px-3 py-2 rounded-lg text-xs font-bold tracking-wider uppercase transition-all duration-200"
                  :class="filter === tab.key
                    ? 'bg-white/8 text-white border border-white/10'
                    : 'text-white/30 hover:text-white/50 border border-transparent'"
                  @click="filter = tab.key as any"
                >
                  <UIcon
                    :name="tab.icon"
                    class="w-3.5 h-3.5"
                  />
                  {{ tab.label }}
                </button>
              </div>
              <div v-else>
                <h2 class="text-sm font-bold text-white/50 uppercase tracking-widest">
                  Conteúdo da trilha
                </h2>
              </div>
              <span class="text-xs text-white/25 tabular-nums">
                {{ filteredLessons.length }} {{ filteredLessons.length === 1 ? 'aula' : 'aulas' }}
              </span>
            </div>

            <!-- Lesson list (agrupada: bloco Nivelamento opcional etc) -->
            <div
              v-if="filteredLessons.length"
              class="flex flex-col gap-7"
            >
              <div
                v-for="(grp, gi) in filteredGroups"
                :key="`grp-${gi}`"
                class="flex flex-col gap-2"
              >
                <!-- Group header -->
                <div
                  v-if="grp.title"
                  class="flex flex-col gap-1.5 px-1 mb-1"
                >
                  <div class="flex items-center gap-3">
                    <h3 class="text-xs font-bold text-white/50 uppercase tracking-widest">
                      {{ grp.title }}
                    </h3>
                    <span
                      v-if="grp.optional"
                      class="text-[9px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md bg-white/[0.06] text-white/40 border border-white/10"
                    >
                      Opcional
                    </span>
                  </div>
                  <p
                    v-if="grp.description"
                    class="text-xs text-white/30 leading-relaxed max-w-2xl"
                  >
                    {{ grp.description }}
                  </p>
                </div>

                <NuxtLink
                  v-for="lesson in grp.lessons"
                  :key="lesson.hashid"
                  :to="`/aulas/${lesson.hashid}?path=${slug}`"
                  class="group relative flex items-center gap-4 p-5 rounded-xl overflow-hidden transition-all duration-300 hover:-translate-y-0.5 hover:shadow-[0_8px_30px_rgba(0,0,0,0.3)]"
                  :style="{
                    background: completedSet.has(lesson.hashid)
                      ? 'linear-gradient(135deg, rgba(34,197,94,0.04), rgba(255,255,255,0.02))'
                      : 'linear-gradient(135deg, rgba(255,255,255,0.04), rgba(255,255,255,0.015))',
                    border: '1px solid rgba(255,255,255,0.08)'
                  }"
                >
                  <!-- Hover accent line -->
                  <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-white/30 via-white/10 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300" />

                  <!-- Number -->
                  <div
                    class="w-10 h-10 rounded-lg flex items-center justify-center shrink-0 transition-all duration-300 group-hover:scale-105"
                    :style="{
                      background: completedSet.has(lesson.hashid)
                        ? 'linear-gradient(135deg, rgba(34,197,94,0.15), rgba(34,197,94,0.05))'
                        : 'linear-gradient(135deg, rgba(255,255,255,0.07), rgba(255,255,255,0.02))',
                      border: completedSet.has(lesson.hashid)
                        ? '1px solid rgba(34,197,94,0.2)'
                        : '1px solid rgba(255,255,255,0.08)'
                    }"
                  >
                    <UIcon
                      v-if="completedSet.has(lesson.hashid)"
                      name="i-lucide-check"
                      class="w-4 h-4 text-green-400"
                    />
                    <span
                      v-else
                      class="text-xs font-bold text-white/25 tabular-nums group-hover:text-white/40 transition-colors"
                    >
                      {{ String(lesson.n).padStart(2, '0') }}
                    </span>
                  </div>

                  <!-- Lesson info -->
                  <div class="flex-1 min-w-0">
                    <h3
                      class="text-sm font-bold truncate transition-colors"
                      :class="completedSet.has(lesson.hashid) ? 'text-white/50' : 'text-white group-hover:text-white/90'"
                    >
                      {{ lesson.title }}
                    </h3>
                    <div class="flex items-center gap-4 mt-1.5">
                      <span
                        v-if="lesson.duration_minutes"
                        class="text-[10px] text-white/25 flex items-center gap-1.5"
                      >
                        <UIcon
                          name="i-lucide-clock"
                          class="w-3 h-3"
                        />
                        {{ lesson.duration_minutes }}min
                      </span>
                      <span
                        v-if="lesson.xp"
                        class="text-[10px] text-white/25 flex items-center gap-1.5"
                      >
                        <XpIcon class="h-4" />
                        {{ lesson.xp }} XP
                      </span>
                      <span
                        v-if="completedSet.has(lesson.hashid)"
                        class="text-[9px] font-bold tracking-wider uppercase text-green-400/60"
                      >
                        Concluída
                      </span>
                    </div>
                  </div>

                  <!-- Access badges -->
                  <span
                    v-if="lesson.access_level === 'free' && hasMultipleAccessLevels"
                    class="text-[9px] font-bold tracking-wider uppercase px-2.5 py-1 rounded-md bg-green-500/10 text-green-400 border border-green-500/15 shrink-0"
                  >
                    Grátis
                  </span>
                  <span
                    v-else-if="lesson.access_level === 'essential' && hasMultipleAccessLevels"
                    class="flex items-center gap-1 text-[9px] font-bold tracking-wider uppercase px-2.5 py-1 rounded-md bg-yellow-500/10 text-yellow-400 border border-yellow-500/15 shrink-0"
                  >
                    <UIcon
                      name="i-lucide-lock"
                      class="w-3 h-3"
                    />
                    Premium
                  </span>
                  <span
                    v-else-if="lesson.access_level === 'complete' && hasMultipleAccessLevels"
                    class="flex items-center gap-1 text-[9px] font-bold tracking-wider uppercase px-2.5 py-1 rounded-md bg-purple-500/10 text-purple-400 border border-purple-500/15 shrink-0"
                  >
                    <UIcon
                      name="i-lucide-lock"
                      class="w-3 h-3"
                    />
                    Max
                  </span>

                  <!-- Arrow -->
                  <div class="w-8 h-8 rounded-lg bg-white/[0.03] border border-white/[0.06] flex items-center justify-center shrink-0 group-hover:bg-white/[0.06] group-hover:border-white/[0.12] transition-all duration-300">
                    <UIcon
                      name="i-lucide-chevron-right"
                      class="w-4 h-4 text-white/15 group-hover:text-white/40 transition-all duration-300 group-hover:translate-x-0.5"
                    />
                  </div>
                </NuxtLink>
              </div>
            </div>

            <!-- Empty filter states -->
            <div
              v-else-if="filter !== 'all'"
              class="rounded-xl border border-dashed border-white/[0.08] p-10 text-center"
            >
              <UIcon
                :name="filter === 'done' ? 'i-lucide-clock' : 'i-lucide-party-popper'"
                class="w-8 h-8 text-white/15 mx-auto mb-3"
              />
              <p class="text-sm text-white/42">
                {{ filter === 'todo' ? 'Todas as aulas foram concluídas!' : 'Nenhuma aula concluída ainda.' }}
              </p>
            </div>

            <div
              v-else
              class="rounded-xl border border-dashed border-white/[0.08] p-10 text-center"
            >
              <UIcon
                name="i-lucide-clock"
                class="w-8 h-8 text-white/15 mx-auto mb-3"
              />
              <p class="text-sm text-white/42">
                Aulas sendo adicionadas em breve.
              </p>
            </div>
          </template>
        </div>

        <!-- Sidebar (1/3) -->
        <div class="space-y-5">
          <!-- Progress ring card -->
          <div
            v-if="enrolled && progress"
            class="relative overflow-hidden p-6 rounded-xl text-center privacy-sensitive"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div
              class="absolute inset-0 pointer-events-none"
              style="background: radial-gradient(circle 200px at 50% 30%, rgba(255,255,255,0.04) 0%, transparent 70%);"
            />
            <div class="relative w-28 h-28 mx-auto mb-4">
              <svg
                viewBox="0 0 36 36"
                class="w-28 h-28 -rotate-90"
              >
                <circle
                  cx="18"
                  cy="18"
                  r="15.9155"
                  fill="none"
                  stroke="rgba(255,255,255,0.06)"
                  stroke-width="2"
                />
                <circle
                  cx="18"
                  cy="18"
                  r="15.9155"
                  fill="none"
                  :stroke="dc.ring"
                  stroke-width="2.5"
                  :stroke-dasharray="`${progress.percentage}, 100`"
                  stroke-linecap="round"
                  class="transition-all duration-700"
                />
              </svg>
              <div class="absolute inset-0 flex flex-col items-center justify-center">
                <span class="text-2xl font-extrabold text-white tabular-nums">{{ progress.percentage }}%</span>
                <span class="text-[9px] text-white/25 uppercase tracking-wider mt-0.5">completo</span>
              </div>
            </div>
            <p class="text-xs text-white/30 tabular-nums">
              {{ progress.completed }} de {{ progress.total }} aulas
            </p>
          </div>

          <!-- Next lesson card -->
          <div
            v-if="enrolled && nextLesson"
            class="relative overflow-hidden p-5 rounded-xl"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.02)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-white/25 via-white/10 to-transparent" />
            <div class="flex items-center gap-2 mb-3">
              <div class="w-1.5 h-1.5 rounded-full bg-blue-400 animate-pulse" />
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/35">
                {{ enrolled ? 'Próxima aula' : 'Primeira aula' }}
              </p>
            </div>
            <NuxtLink
              :to="`/aulas/${nextLesson.hashid}?path=${slug}`"
              class="block group"
            >
              <p class="text-sm font-bold text-white mb-3 group-hover:text-white/80 transition-colors">
                {{ nextLesson.title }}
              </p>
              <button class="w-full flex items-center justify-center gap-2 px-4 py-3 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)] hover:-translate-y-0.5">
                <UIcon
                  name="i-lucide-play"
                  class="w-3.5 h-3.5"
                />
                {{ enrolled ? 'Continuar' : 'Começar' }}
              </button>
            </NuxtLink>
          </div>

          <!-- Certificate card -->
          <div
            v-if="enrolled"
            class="p-5 ef-card ef-card-line"
          >
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-award"
                class="w-4 h-4 text-white/25"
              />
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/35">
                Certificado
              </p>
            </div>
            <div
              v-if="progress?.percentage === 100"
              class="flex items-center gap-2"
            >
              <div class="w-2 h-2 rounded-full bg-green-400" />
              <p class="text-sm text-green-400 font-bold">
                Desbloqueado
              </p>
            </div>
            <div v-else>
              <div class="flex items-center gap-2 mb-2">
                <UIcon
                  name="i-lucide-lock"
                  class="w-3.5 h-3.5 text-white/20"
                />
                <p class="text-xs text-white/40">
                  Bloqueado
                </p>
              </div>
              <p class="text-[10px] text-white/40">
                Faltam {{ (progress?.total || 0) - (progress?.completed || 0) }} {{ (progress?.total || 0) - (progress?.completed || 0) === 1 ? 'aula' : 'aulas' }} para desbloquear
              </p>
            </div>
          </div>

          <!-- Info card -->
          <div class="p-5 ef-card ef-card-line">
            <p class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-4">
              Detalhes
            </p>
            <div class="space-y-3">
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-signal"
                    class="w-3.5 h-3.5"
                  />
                  Dificuldade
                </span>
                <DifficultyStars :difficulty="path?.difficulty || 'beginner'" />
              </div>
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-book-open"
                    class="w-3.5 h-3.5"
                  />
                  Aulas
                </span>
                <span class="text-xs font-bold text-white tabular-nums">{{ path?.lessons?.length || 0 }}</span>
              </div>
              <div
                v-if="path?.estimated_hours"
                class="flex items-center justify-between"
              >
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-calendar"
                    class="w-3.5 h-3.5"
                  />
                  Duração estimada
                </span>
                <span class="text-xs font-bold text-white tabular-nums">{{ path.estimated_hours }}h</span>
              </div>
              <div
                v-if="totalXp"
                class="flex items-center justify-between"
              >
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <XpIcon class="h-4" />
                  XP total
                </span>
                <span class="text-xs font-bold text-white tabular-nums">{{ totalXp }}</span>
              </div>
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-graduation-cap"
                    class="w-3.5 h-3.5"
                  />
                  Certificado
                </span>
                <span class="text-xs font-bold text-green-400">Sim</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
