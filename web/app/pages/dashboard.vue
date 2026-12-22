<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { user } = useAuth()
const { $api } = useApi()

interface EnrollmentItem {
  hashid: string
  status: string
  learning_path: { hashid: string, title: string, slug: string, description: string, modules?: Array<{ title: string }> }
}

interface PathProgressData {
  total: number
  completed: number
  percentage: number
  lessons: Array<{ lesson_id: string, lesson_title: string, status: string, completed_at: string | null }>
}

const serverError = ref(false)

function handleApiError(e: unknown): [] {
  const err = e as { status?: number, statusCode?: number }
  const status = err?.status || err?.statusCode || 0
  if (status >= 500 || status === 0) {
    serverError.value = true
  }
  return []
}

const { data: enrollments } = useAsyncData('enrollments', () =>
  $api<EnrollmentItem[]>('/v1/enrollments').catch(handleApiError),
{ default: () => [], server: false }
)

const { data: allPaths } = useAsyncData('all-paths', () =>
  $api<Array<{ hashid: string, title: string, slug: string }>>('/v1/learning_paths').catch(handleApiError),
{ default: () => [], server: false }
)

const { data: certificates } = useAsyncData('certificates', () =>
  $api<Array<{ id: string, code: string, issued_at: string, pdf_url: string | null, learning_path?: { title: string, slug: string } }>>('/v1/certificates').catch(handleApiError),
{ default: () => [], server: false }
)

interface MyRank {
  rank: number | null
  total_xp: number
  level: number
  total_users: number
  percentile: number
  top_percent: number
}

const { data: myRank } = useAsyncData('my-rank', () =>
  $api<MyRank>('/v1/ranking/me').catch(() => null),
{ default: () => null, server: false }
)

const { recommendations, fetchRecommendations } = useRecommendations()

onMounted(() => {
  fetchRecommendations().catch(() => { /* fallback já tratado no composable */ })
})

const recommendedLabs = computed(() => recommendations.value.recommended.slice(0, 3))
const rankName = computed(() => recommendations.value.stats?.rank ?? null)
const nextRankName = computed(() => recommendations.value.stats?.next_rank ?? null)

const pathProgressMap = ref<Record<string, { total: number, completed: number, percentage: number, nextLesson?: { id: string, title: string } }>>({})

async function loadPathProgress() {
  if (!enrollments.value?.length) return
  const promises = enrollments.value.map(async (enrollment) => {
    try {
      const data = await $api<PathProgressData>(`/v1/learning_paths/${enrollment.learning_path.slug}/progress`)
      const nextLesson = (data.lessons || []).find(l => l.status !== 'completed')
      pathProgressMap.value[enrollment.learning_path.hashid] = {
        total: data.total || 0,
        completed: data.completed || 0,
        percentage: data.percentage || 0,
        nextLesson: nextLesson ? { id: nextLesson.lesson_id, title: nextLesson.lesson_title } : undefined
      }
    } catch (e: unknown) {
      const err = e as { status?: number, statusCode?: number }
      const status = err?.status || err?.statusCode || 0
      if (status >= 500 || status === 0) {
        serverError.value = true
      }
      pathProgressMap.value[enrollment.learning_path.hashid] = { total: 0, completed: 0, percentage: 0 }
    }
  })
  await Promise.all(promises)
}

await loadPathProgress()

const continueFrom = computed(() => {
  for (const enrollment of (enrollments.value || [])) {
    const progress = pathProgressMap.value[enrollment.learning_path.hashid]
    if (progress?.nextLesson) {
      return {
        pathTitle: enrollment.learning_path.title,
        pathSlug: enrollment.learning_path.slug,
        lessonId: progress.nextLesson.id,
        lessonTitle: progress.nextLesson.title,
        completed: progress.completed,
        total: progress.total,
        percentage: progress.percentage
      }
    }
  }
  return null
})

const pathImages: Record<string, string> = {
  'do-zero-ao-pentest': '/images/attack-surface-mapping.webp',
  'fundamentos-ti-seguranca': '/images/threat-hunting-detection.webp',
  'pentest-web': '/images/web-api-pentesting.webp',
  'red-team-fundamentals': '/images/reverse-engineering.webp',
  'seguranca-ofensiva-essencial': '/images/vulnerability-assessment.webp',
  'criptografia-tls-pqc': '/images/crypto-tls-pqc.webp',
  'blue-team-dfir': '/images/blue-team-dfir.webp'
}

function progressBarColor(pct: number): string {
  if (pct >= 100) return 'rgba(255,255,255,0.7)'
  return 'rgba(255,255,255,0.4)'
}

const skillLabels: Record<string, string> = {
  'fundamentos-ti-seguranca': 'Fundamentos',
  'seguranca-ofensiva-essencial': 'Ofensiva',
  'do-zero-ao-pentest': 'Pentest',
  'pentest-web': 'Web Security',
  'red-team-fundamentals': 'Red Team',
  'criptografia-tls-pqc': 'Criptografia',
  'blue-team-dfir': 'Blue Team'
}

const skillIcons: Record<string, string> = {
  'do-zero-ao-pentest': 'i-lucide-target',
  'fundamentos-ti-seguranca': 'i-lucide-shield',
  'pentest-web': 'i-lucide-globe',
  'red-team-fundamentals': 'i-lucide-skull',
  'seguranca-ofensiva-essencial': 'i-lucide-sword',
  'criptografia-tls-pqc': 'i-lucide-lock',
  'blue-team-dfir': 'i-lucide-search'
}

const skillColors: Record<string, { bg: string, text: string, bar: string }> = {}

const defaultSkillColor = { bg: 'bg-ef-container', text: 'text-ef-subdued', bar: 'rgba(255,255,255,0.4)' }

const radarSize = 260
const radarCenter = radarSize / 2
const radarRadius = 100

function radarPoint(index: number, total: number, value: number) {
  const angle = (Math.PI * 2 * index) / total - Math.PI / 2
  const r = (value / 100) * radarRadius
  return {
    x: radarCenter + r * Math.cos(angle),
    y: radarCenter + r * Math.sin(angle)
  }
}

function radarLabelPos(index: number, total: number) {
  const angle = (Math.PI * 2 * index) / total - Math.PI / 2
  const r = radarRadius + 28
  return {
    x: radarCenter + r * Math.cos(angle),
    y: radarCenter + r * Math.sin(angle)
  }
}

const radarPolygon = computed(() => {
  if (!skills.value.length) return ''
  return skills.value.map((s, i) => {
    const pct = Math.max(s.percentage, 3)
    const p = radarPoint(i, skills.value.length, pct)
    return `${p.x},${p.y}`
  }).join(' ')
})

function radarRingPoints(level: number) {
  const n = Math.max(skills.value.length, 3)
  return Array.from({ length: n }, (_, i) => {
    const p = radarPoint(i, n, level)
    return `${p.x},${p.y}`
  }).join(' ')
}

function skillLevel(pct: number): string {
  if (pct >= 75) return 'Avançado'
  if (pct >= 50) return 'Intermediário'
  if (pct >= 25) return 'Básico'
  return 'Iniciante'
}

const skills = computed(() => {
  const enrolledSlugs = new Set((enrollments.value || []).map(e => e.learning_path.slug))
  const enrollmentMap = Object.fromEntries((enrollments.value || []).map(e => [e.learning_path.slug, e]))

  return (allPaths.value || []).map((path) => {
    const enrollment = enrollmentMap[path.slug]
    const progress = enrollment ? pathProgressMap.value[enrollment.learning_path.hashid] : null
    const pct = progress?.percentage || 0
    const colors = skillColors[path.slug] || defaultSkillColor
    return {
      slug: path.slug,
      title: skillLabels[path.slug] || path.title,
      icon: skillIcons[path.slug] || 'i-lucide-book-open',
      percentage: pct,
      level: skillLevel(pct),
      completed: progress?.completed || 0,
      total: progress?.total || 0,
      enrolled: enrolledSlugs.has(path.slug),
      colors
    }
  })
})
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Welcome banner -->
    <div class="border-b border-ef-secondary">
      <div class="max-w-6xl mx-auto px-6 py-8">
        <div class="flex items-center gap-4">
          <div class="w-12 h-12 rounded-full bg-ef-container border border-ef-primary flex items-center justify-center shrink-0">
            <span class="text-lg font-bold text-ef-secondary privacy-sensitive">
              {{ (user?.name ?? 'A')[0]?.toUpperCase() }}
            </span>
          </div>
          <div>
            <h1 class="text-xl font-bold tracking-tight text-ef-primary privacy-sensitive">
              Bem-vindo de volta, {{ user?.name?.split(' ')[0] || 'aluno' }}
            </h1>
            <p class="text-sm text-ef-subdued mt-0.5">
              O que vamos hackear hoje?
            </p>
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
          Servidor indisponível, alguns dados podem estar incompletos
        </p>
      </div>

      <!-- Continue card (full width, prominent) -->
      <section
        v-if="continueFrom"
        class="mb-8"
      >
        <div class="relative overflow-hidden ef-card">
          <div class="absolute left-0 top-0 bottom-0 w-1 bg-white/20" />

          <div class="flex items-stretch">
            <!-- Thumbnail -->
            <div class="hidden sm:block w-48 shrink-0 relative overflow-hidden">
              <img
                :src="pathImages[continueFrom.pathSlug] || '/images/attack-surface-mapping.webp'"
                :alt="continueFrom.pathTitle"
                class="absolute inset-0 w-full h-full object-cover opacity-60"
              >
              <div class="absolute inset-0 bg-gradient-to-r from-transparent to-[#0a0a0a]" />
            </div>

            <!-- Content -->
            <div class="flex-1 p-6 pl-7 sm:pl-6">
              <div class="flex items-center gap-2 mb-3">
                <div class="w-1.5 h-1.5 rounded-full bg-blue-400 animate-pulse" />
                <p class="text-[10px] font-bold tracking-widest uppercase text-ef-subdued">
                  Continue de onde parou
                </p>
              </div>

              <NuxtLink
                :to="`/trilhas/${continueFrom.pathSlug}`"
                class="text-xs text-ef-subdued hover:text-ef-secondary transition-colors"
              >
                {{ continueFrom.pathTitle }}
              </NuxtLink>

              <div class="mt-3 mb-4">
                <div class="flex items-center justify-between mb-1.5">
                  <span class="text-xs text-ef-hint tabular-nums">{{ continueFrom.completed }} de {{ continueFrom.total }} aulas</span>
                  <span class="text-xs font-bold text-ef-primary tabular-nums">{{ continueFrom.percentage }}%</span>
                </div>
                <div class="w-full bg-ef-track rounded-full h-2 overflow-hidden">
                  <div
                    class="h-full rounded-full bg-white/50 transition-all duration-500"
                    :style="{ width: `${continueFrom.percentage}%` }"
                  />
                </div>
              </div>

              <NuxtLink :to="`/aulas/${continueFrom.lessonId}?path=${continueFrom.pathSlug}`">
                <button class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-sm transition-colors hover:bg-white/90">
                  <UIcon
                    name="i-lucide-play"
                    class="w-4 h-4"
                  />
                  {{ continueFrom.lessonTitle }}
                </button>
              </NuxtLink>
            </div>
          </div>
        </div>
      </section>

      <!-- Próximos passos (labs recomendados) -->
      <section
        v-if="recommendedLabs.length"
        class="mb-8"
      >
        <div class="flex items-center gap-2 mb-5">
          <UIcon
            name="i-lucide-sparkles"
            class="w-4 h-4 text-ef-hint"
          />
          <p class="text-xs font-bold tracking-widest uppercase text-ef-subdued">
            Próximos passos
          </p>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <NuxtLink
            v-for="rec in recommendedLabs"
            :key="rec.slug"
            :to="`/labs/${rec.slug}`"
            class="ef-card ef-card-line group block p-5"
          >
            <div class="flex items-center justify-between mb-3">
              <span
                v-if="rec.tag_role"
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md bg-white/[0.05] border border-white/[0.08] text-ef-secondary"
              >{{ rec.tag_role }}</span>
              <span
                v-if="rec.xp_reward"
                class="flex items-center gap-1 text-[10px] font-bold text-amber-300"
              >
                <UIcon
                  name="i-lucide-zap"
                  class="w-3 h-3"
                />
                +{{ rec.xp_reward }} XP
              </span>
            </div>

            <h3 class="text-sm font-bold text-ef-primary mb-1.5 group-hover:text-white/90 transition-colors">
              {{ rec.title || rec.slug }}
            </h3>
            <p class="text-xs text-ef-subdued leading-relaxed mb-3 line-clamp-2">
              {{ rec.reason }}
            </p>

            <div class="flex items-center gap-3 text-[10px] text-ef-hint">
              <span
                v-if="rec.eta"
                class="flex items-center gap-1"
              >
                <UIcon
                  name="i-lucide-clock"
                  class="w-3 h-3"
                />
                {{ rec.eta }}
              </span>
              <span
                v-if="rec.focus"
                class="flex items-center gap-1"
              >
                <UIcon
                  name="i-lucide-target"
                  class="w-3 h-3"
                />
                {{ rec.focus }}
              </span>
            </div>
          </NuxtLink>
        </div>
      </section>

      <div class="grid lg:grid-cols-3 gap-6">
        <!-- Main column (2/3) -->
        <div class="lg:col-span-2 space-y-6">
          <!-- Minhas trilhas -->
          <section>
            <div class="flex items-center justify-between mb-5">
              <div class="flex items-center gap-2">
                <UIcon
                  name="i-lucide-route"
                  class="w-4 h-4 text-ef-hint"
                />
                <p class="text-xs font-bold tracking-widest uppercase text-ef-subdued">
                  Minhas trilhas
                </p>
              </div>
              <NuxtLink
                to="/trilhas"
                class="text-xs text-ef-hint hover:text-ef-secondary flex items-center gap-1 transition-colors"
              >
                Ver todas
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3 h-3"
                />
              </NuxtLink>
            </div>

            <div
              v-if="enrollments?.length"
              class="space-y-3"
            >
              <NuxtLink
                v-for="enrollment in enrollments"
                :key="enrollment.hashid"
                :to="`/trilhas/${enrollment.learning_path.slug}`"
                class="group flex items-stretch ef-card overflow-hidden"
              >
                <!-- Thumbnail -->
                <div class="hidden sm:block w-20 shrink-0 relative">
                  <img
                    :src="pathImages[enrollment.learning_path.slug] || '/images/vulnerability-assessment.webp'"
                    :alt="enrollment.learning_path.title"
                    class="absolute inset-0 w-full h-full object-cover opacity-40"
                  >
                </div>

                <div class="flex-1 p-4 min-w-0">
                  <div class="flex items-center justify-between mb-2">
                    <h3 class="text-sm font-bold text-ef-primary truncate group-hover:text-white/90">
                      {{ enrollment.learning_path.title }}
                    </h3>
                    <span
                      v-if="enrollment.status === 'completed'"
                      class="text-[9px] font-bold tracking-wider uppercase px-2 py-0.5 rounded bg-ef-container-hover text-ef-secondary border border-ef-emphasis shrink-0 ml-2"
                    >
                      Concluída
                    </span>
                  </div>

                  <template v-if="pathProgressMap[enrollment.learning_path.hashid]">
                    <div class="flex items-center gap-3 mb-1.5">
                      <div class="flex-1 bg-ef-track rounded-full h-1.5 overflow-hidden">
                        <div
                          class="h-full rounded-full transition-all duration-500"
                          :style="{
                            width: `${pathProgressMap[enrollment.learning_path.hashid]?.percentage ?? 0}%`,
                            backgroundColor: progressBarColor(pathProgressMap[enrollment.learning_path.hashid]?.percentage ?? 0)
                          }"
                        />
                      </div>
                      <span class="text-xs font-bold text-ef-primary tabular-nums shrink-0 privacy-sensitive">
                        {{ pathProgressMap[enrollment.learning_path.hashid]?.percentage ?? 0 }}%
                      </span>
                    </div>
                    <p class="text-[10px] text-ef-subdued tabular-nums privacy-sensitive">
                      {{ pathProgressMap[enrollment.learning_path.hashid]?.completed ?? 0 }}/{{ pathProgressMap[enrollment.learning_path.hashid]?.total ?? 0 }} aulas
                    </p>
                  </template>
                </div>

                <div class="flex items-center pr-4">
                  <UIcon
                    name="i-lucide-chevron-right"
                    class="w-4 h-4 text-ef-ghost group-hover:text-ef-hint transition-colors"
                  />
                </div>
              </NuxtLink>
            </div>

            <!-- Empty state -->
            <div
              v-else
              class="rounded-xl border border-dashed border-ef-primary p-10 text-center"
            >
              <img
                src="/illustrations/servicehero.svg"
                alt=""
                class="w-32 h-auto mx-auto mb-5 opacity-40"
              >
              <p
                class="text-sm text-ef-subdued mb-2"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                Nenhuma trilha matriculada
              </p>
              <p class="text-xs text-ef-hint mb-5">
                Escolha uma trilha e comece sua jornada em segurança.
              </p>
              <NuxtLink to="/trilhas">
                <button class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-sm transition-all hover:bg-white/90">
                  <UIcon
                    name="i-lucide-route"
                    class="w-4 h-4"
                  />
                  Explorar trilhas
                </button>
              </NuxtLink>
            </div>
          </section>
        </div>

        <!-- Sidebar (1/3) -->
        <div class="space-y-5">
          <!-- Certificados -->
          <section class="p-5 ef-card ef-card-line">
            <div class="flex items-center justify-between mb-4">
              <div class="flex items-center gap-2">
                <p class="text-[10px] font-bold tracking-widest uppercase text-ef-subdued">
                  Certificados
                </p>
              </div>
              <NuxtLink
                to="/certificados"
                class="text-[10px] text-ef-hint hover:text-ef-secondary transition-colors flex items-center gap-1"
              >
                Ver todos
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3 h-3"
                />
              </NuxtLink>
            </div>

            <div
              v-if="certificates?.length"
              class="space-y-2.5"
            >
              <NuxtLink
                v-for="cert in certificates.slice(0, 3)"
                :key="cert.id"
                :to="`/certificados/${cert.code}`"
                class="flex items-center gap-3 p-3 rounded-lg bg-ef-container-inset border border-ef-primary hover:border-ef-emphasis transition-colors group"
              >
                <div class="w-12 h-8 rounded-md overflow-hidden border border-white/[0.08] shrink-0">
                  <img
                    src="/images/cert-template-dark.webp"
                    alt=""
                    class="w-full h-full object-cover"
                  >
                </div>
                <div class="flex-1 min-w-0">
                  <p class="text-xs font-semibold text-ef-secondary truncate privacy-sensitive">
                    {{ cert.learning_path?.title || 'Certificado' }}
                  </p>
                  <div class="flex items-center gap-2 mt-0.5 privacy-sensitive">
                    <span class="text-[10px] text-ef-hint tabular-nums">{{ new Date(cert.issued_at).toLocaleDateString('pt-BR') }}</span>
                    <span class="text-[10px] text-ef-ghost font-mono">{{ cert.code }}</span>
                  </div>
                </div>
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3.5 h-3.5 text-ef-ghost group-hover:text-ef-hint transition-colors shrink-0"
                />
              </NuxtLink>
            </div>
            <div
              v-else
              class="text-center py-3"
            >
              <UIcon
                name="i-lucide-lock"
                class="w-6 h-6 text-ef-ghost mx-auto mb-2"
              />
              <p class="text-[10px] text-ef-subdued leading-relaxed">
                Complete uma trilha para ganhar seu primeiro certificado.
              </p>
            </div>
          </section>

          <!-- Ranking teaser -->
          <NuxtLink
            to="/ranking"
            class="group block p-5 ef-card ef-card-line transition-colors hover:border-ef-emphasis"
          >
            <div class="flex items-center justify-between gap-3 mb-4">
              <div>
                <p class="text-sm font-bold text-ef-primary group-hover:text-white/90">Ranking</p>
                <p class="text-[10px] text-ef-hint">Classificação geral</p>
              </div>
              <span
                v-if="rankName"
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-500/10 text-emerald-400 text-[10px] font-bold tracking-wide uppercase"
                :title="nextRankName ? `Próximo rank: ${nextRankName}` : rankName"
              >
                <UIcon
                  name="i-lucide-shield-check"
                  class="w-3 h-3"
                />
                {{ rankName }}
              </span>
            </div>

            <template v-if="myRank?.rank">
              <div class="flex items-center justify-between mb-3">
                <div>
                  <p class="text-2xl font-extrabold text-white tabular-nums">#{{ myRank.rank }}</p>
                  <p class="text-[10px] text-ef-hint">de {{ myRank.total_users }} alunos</p>
                </div>
                <div class="text-right">
                  <p class="text-lg font-bold text-yellow-400 tabular-nums">Top {{ myRank.top_percent }}%</p>
                  <p class="text-[10px] text-ef-hint">{{ myRank.total_xp }} XP</p>
                </div>
              </div>
              <div class="w-full h-1.5 rounded-full bg-white/[0.06] overflow-hidden">
                <div
                  class="h-full rounded-full bg-gradient-to-r from-yellow-500 to-amber-400 transition-all duration-500"
                  :style="{ width: `${myRank.percentile}%` }"
                />
              </div>
            </template>

            <template v-else>
              <p class="text-xs text-ef-hint mb-3">Complete aulas para aparecer no ranking</p>
            </template>

            <div class="flex items-center justify-end mt-3 pt-3 border-t border-ef-primary">
              <span class="text-xs text-ef-hint flex items-center gap-1 group-hover:text-ef-secondary transition-colors">
                Ver ranking completo
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3 h-3"
                />
              </span>
            </div>
          </NuxtLink>

          <!-- Skill Matrix - Radar -->
          <section
            v-if="allPaths?.length"
            class="ef-card ef-card-line p-5"
          >
            <div class="flex items-center gap-2 mb-5">
              <UIcon
                name="i-lucide-radar"
                class="w-4 h-4 text-ef-hint"
              />
              <p class="text-[10px] font-bold tracking-widest uppercase text-ef-subdued">
                Skill Matrix
              </p>
            </div>

            <div class="flex justify-center privacy-sensitive">
              <svg
                :width="radarSize"
                :height="radarSize"
                class="overflow-visible"
              >
                <!-- Grid rings -->
                <polygon
                  v-for="level in [25, 50, 75, 100]"
                  :key="level"
                  :points="radarRingPoints(level)"
                  fill="none"
                  :stroke="level === 100 ? 'rgba(255,255,255,0.08)' : 'rgba(255,255,255,0.04)'"
                  stroke-width="1"
                />

                <!-- Axis lines -->
                <line
                  v-for="(skill, i) in skills"
                  :key="'axis-' + i"
                  :x1="radarCenter"
                  :y1="radarCenter"
                  :x2="radarPoint(i, skills.length, 100).x"
                  :y2="radarPoint(i, skills.length, 100).y"
                  stroke="rgba(255,255,255,0.04)"
                  stroke-width="1"
                />

                <!-- Data polygon -->
                <polygon
                  :points="radarPolygon"
                  fill="rgba(255,255,255,0.06)"
                  stroke="rgba(255,255,255,0.35)"
                  stroke-width="1.5"
                  stroke-linejoin="round"
                />

                <!-- Data points -->
                <circle
                  v-for="(skill, i) in skills"
                  :key="'dot-' + i"
                  :cx="radarPoint(i, skills.length, Math.max(skill.percentage, 3)).x"
                  :cy="radarPoint(i, skills.length, Math.max(skill.percentage, 3)).y"
                  r="3"
                  fill="white"
                  opacity="0.7"
                />

                <!-- Labels -->
                <text
                  v-for="(skill, i) in skills"
                  :key="'label-' + i"
                  :x="radarLabelPos(i, skills.length).x"
                  :y="radarLabelPos(i, skills.length).y"
                  text-anchor="middle"
                  dominant-baseline="central"
                  class="fill-white/40 text-[9px] font-bold tracking-wider uppercase"
                  style="font-family: Inter, sans-serif;"
                >
                  {{ skill.title }}
                </text>

                <!-- Percentage labels -->
                <text
                  v-for="(skill, i) in skills"
                  :key="'pct-' + i"
                  :x="radarLabelPos(i, skills.length).x"
                  :y="radarLabelPos(i, skills.length).y + 12"
                  text-anchor="middle"
                  dominant-baseline="central"
                  class="fill-white/20 text-[8px] tabular-nums"
                  style="font-family: Inter, sans-serif;"
                >
                  {{ skill.percentage }}%
                </text>
              </svg>
            </div>
          </section>
        </div>
      </div>
    </div>
  </div>
</template>
