<script setup lang="ts">
import { usePayloadCache } from '~/composables/usePayloadCache'

const payloadCache = usePayloadCache()

const route = useRoute()
const { $api } = useApi()

interface ProfilePath {
  title: string
  slug: string
  status: string
  total_lessons: number
  completed_lessons: number
  progress_percent: number
}

interface ProfileCert {
  code: string
  path_title: string
  issued_at: string
}

interface ProfileExamCert {
  code: string
  abbreviation: string
  certification_title: string
  badge_image_url: string | null
  issued_at: string
}

interface ProfileData {
  user: {
    username: string
    name: string
    avatar_url: string | null
    bio: string | null
    created_at: string
    total_xp: number
    level: number
    rank?: string | null
    next_rank?: string | null
    rank_floor_xp?: number | null
    next_rank_xp?: number | null
    tier: string
    hat_color: string
    profile_banner: string
    github_url: string | null
    linkedin_url: string | null
    twitter_url: string | null
    youtube_url: string | null
    reddit_url: string | null
    website_url: string | null
  }
  stats: {
    lessons_completed: number
    paths_enrolled: number
    paths_completed: number
    certificates: number
    current_streak: number
  }
  activity: Record<string, number>
  paths: ProfilePath[]
  certificates: ProfileCert[]
  exam_certifications?: ProfileExamCert[]
}

const { data: profile, error } = await useAsyncData(
  `profile-${route.params.username}`,
  () => $api<ProfileData>(`/v1/u/${route.params.username}`),
  { getCachedData: payloadCache }
)

function memberSince(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR', { month: 'long', year: 'numeric' })
}

const socialPrefixes: Record<string, string> = {
  github_url: 'https://github.com/',
  linkedin_url: 'https://linkedin.com/in/',
  twitter_url: 'https://x.com/',
  youtube_url: 'https://youtube.com/@',
  reddit_url: 'https://reddit.com/u/'
}

function socialHref(key: string, value: string | null | undefined): string {
  if (!value) return ''
  if (value.startsWith('http://') || value.startsWith('https://')) return value
  const prefix = socialPrefixes[key]
  if (prefix) return prefix + value.replace(/^@/, '')
  return 'https://' + value
}

const hasSocials = computed(() =>
  !!(profile.value?.user.github_url || profile.value?.user.linkedin_url || profile.value?.user.twitter_url || profile.value?.user.youtube_url || profile.value?.user.reddit_url || profile.value?.user.website_url)
)

const isMax = computed(() => profile.value?.user.tier === 'complete')
const isPremium = computed(() => profile.value?.user.tier === 'essential')
const showHat = computed(() => isMax.value || isPremium.value)

const hatFilters = new Map<string, string>([
  ['red', 'none'],
  ['black', 'invert(1) saturate(0) brightness(0.45) contrast(8)'],
  ['white', 'grayscale(1) brightness(100)'],
  ['grey', 'grayscale(1) brightness(2.2)']
])

const hatFilter = computed(() => {
  const color = isMax.value ? (profile.value?.user.hat_color ?? 'white') : 'white'
  return hatFilters.get(color) ?? 'none'
})

const bannerSrc = computed(() => {
  const banner = profile.value?.user.profile_banner ?? 'cyber-map'
  return `/banners/${banner}.webp`
})

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR')
}

function levelTitle(level: number): string {
  if (level < 1) return 'Iniciante'
  if (level < 3) return 'Aprendiz'
  if (level < 5) return 'Explorador'
  if (level < 10) return 'Hacker'
  if (level < 20) return 'Especialista'
  return 'Elite'
}

// Rank nomeado vindo do backend, com fallback para o título por nível
const rankName = computed(() => profile.value?.user.rank || levelTitle(profile.value?.user.level ?? 0))
const nextRank = computed(() => profile.value?.user.next_rank ?? null)

const rankProgress = computed(() => {
  const u = profile.value?.user
  if (!u) return 0
  const floor = u.rank_floor_xp ?? 0
  const ceil = u.next_rank_xp ?? 0
  if (ceil <= floor) return 100
  const pct = Math.round(((u.total_xp - floor) / (ceil - floor)) * 100)
  return Math.min(100, Math.max(0, pct))
})

useHead({
  title: profile.value?.user?.username
    ? `${profile.value.user.username} - Effront Academy`
    : 'Perfil - Effront Academy'
})
</script>

<template>
  <div>
    <!-- Banner -->
    <div
      v-if="profile && !error"
      class="relative w-full h-40 sm:h-52 overflow-hidden"
    >
      <img
        :src="bannerSrc"
        alt=""
        class="absolute inset-0 w-full h-full object-cover"
      >
      <div class="absolute inset-0 bg-gradient-to-t from-[#0a0a0a] via-transparent to-transparent" />
    </div>

    <div class="px-6">
      <div class="max-w-4xl mx-auto">
        <div
          v-if="error"
          class="text-center py-20"
        >
          <p class="text-5xl font-extrabold text-white/10 mb-4">
            404
          </p>
          <p class="text-sm text-white/40">
            Perfil não encontrado
          </p>
          <NuxtLink
            to="/"
            class="text-sm text-white/50 hover:text-white mt-4 inline-block"
          >
            Voltar ao início
          </NuxtLink>
        </div>

        <template v-else-if="profile">
          <!-- Header -->
          <div class="flex items-start gap-6 mb-10 relative z-10">
            <div class="relative shrink-0 -mt-12">
              <div
                :class="[
                  'w-28 h-28 rounded-full bg-[#1a1a1a] flex items-center justify-center text-3xl font-bold text-white/60 border-4 shadow-xl shadow-black/50',
                  showHat ? 'border-red-500/50 shadow-[0_0_20px_rgba(239,68,68,0.2)]' : 'border-[#2a2a2a]'
                ]"
              >
                <img
                  v-if="profile.user.avatar_url"
                  :src="profile.user.avatar_url"
                  :alt="profile.user.username"
                  class="w-full h-full rounded-full object-cover"
                >
                <span v-else>{{ profile.user.name?.charAt(0)?.toUpperCase() || '?' }}</span>
              </div>
              <img
                v-if="showHat"
                src="/badges/red-hat.webp"
                alt="Assinante"
                class="absolute -top-9 -right-5 w-24 h-24 object-contain drop-shadow-lg pointer-events-none"
                :style="{ transform: 'rotate(15deg)', filter: hatFilter }"
              >
            </div>

            <div class="flex-1 min-w-0">
              <div class="flex items-center gap-2.5">
                <h1 class="text-2xl font-bold tracking-tight text-white">
                  {{ profile.user.username }}
                </h1>
                <span
                  v-if="isMax"
                  class="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-red-500/15 border border-red-500/25 text-red-400 text-[10px] font-bold tracking-widest uppercase"
                >
                  <UIcon
                    name="i-lucide-crown"
                    class="w-3 h-3"
                  />
                  Max
                </span>
                <span
                  v-else-if="isPremium"
                  class="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-amber-500/15 border border-amber-500/25 text-amber-400 text-[10px] font-bold tracking-widest uppercase"
                >
                  Premium
                </span>
              </div>
              <p
                v-if="profile.user.name"
                class="text-sm text-neutral-500 mt-0.5"
              >
                {{ profile.user.name }}
              </p>
              <p
                v-if="profile.user.bio"
                class="text-sm text-neutral-400 mt-2 max-w-lg"
              >
                {{ profile.user.bio }}
              </p>
              <div class="flex items-center gap-4 mt-3">
                <span
                  class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-500/10 text-emerald-400 text-[11px] font-bold tracking-wide uppercase"
                  :title="nextRank ? `${rankProgress}% rumo a ${nextRank}` : rankName"
                >
                  <UIcon
                    name="i-lucide-shield-check"
                    class="w-3 h-3"
                  />
                  {{ rankName }}
                </span>
                <span
                  v-if="profile.stats.current_streak > 0"
                  class="inline-flex items-center gap-1 text-[11px] font-bold text-orange-300/80"
                  :title="`${profile.stats.current_streak} dias seguidos de atividade`"
                >
                  <UIcon
                    name="i-lucide-flame"
                    class="w-3.5 h-3.5 text-orange-400"
                  />
                  {{ profile.stats.current_streak }} dias seguidos
                </span>
                <span class="text-[10.5px] text-white/30">
                  Membro desde {{ memberSince(profile.user.created_at) }}
                </span>
              </div>

              <!-- Progresso rumo ao próximo rank -->
              <div
                v-if="nextRank"
                class="mt-3 max-w-xs"
              >
                <div class="flex items-center justify-between mb-1">
                  <span class="text-[10px] text-white/30 tracking-wide uppercase">Próximo rank</span>
                  <span class="text-[10px] font-bold text-white/50">{{ nextRank }}</span>
                </div>
                <div class="w-full h-1.5 rounded-full bg-white/[0.06] overflow-hidden">
                  <div
                    class="h-full rounded-full bg-gradient-to-r from-emerald-500 to-emerald-400 transition-all duration-500"
                    :style="{ width: `${rankProgress}%` }"
                  />
                </div>
              </div>
              <!-- Social links -->
              <div
                v-if="hasSocials"
                class="flex items-center gap-2 mt-3"
              >
                <a
                  v-if="profile.user.github_url"
                  :href="socialHref('github_url', profile.user.github_url)"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 p-1.5 sm:px-2.5 sm:py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
                >
                  <UIcon
                    name="i-lucide-github"
                    class="w-3.5 h-3.5"
                  />
                  <span class="hidden sm:inline">GitHub</span>
                </a>
                <a
                  v-if="profile.user.linkedin_url"
                  :href="socialHref('linkedin_url', profile.user.linkedin_url)"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 p-1.5 sm:px-2.5 sm:py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
                >
                  <UIcon
                    name="i-lucide-linkedin"
                    class="w-3.5 h-3.5"
                  />
                  <span class="hidden sm:inline">LinkedIn</span>
                </a>
                <a
                  v-if="profile.user.twitter_url"
                  :href="socialHref('twitter_url', profile.user.twitter_url)"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 p-1.5 sm:px-2.5 sm:py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
                >
                  <UIcon
                    name="i-lucide-twitter"
                    class="w-3.5 h-3.5"
                  />
                  <span class="hidden sm:inline">X</span>
                </a>
                <a
                  v-if="profile.user.youtube_url"
                  :href="socialHref('youtube_url', profile.user.youtube_url)"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 p-1.5 sm:px-2.5 sm:py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
                >
                  <UIcon
                    name="i-simple-icons-youtube"
                    class="w-3.5 h-3.5"
                  />
                  <span class="hidden sm:inline">YouTube</span>
                </a>
                <a
                  v-if="profile.user.reddit_url"
                  :href="socialHref('reddit_url', profile.user.reddit_url)"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 p-1.5 sm:px-2.5 sm:py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
                >
                  <UIcon
                    name="i-simple-icons-reddit"
                    class="w-3.5 h-3.5"
                  />
                  <span class="hidden sm:inline">Reddit</span>
                </a>
                <a
                  v-if="profile.user.website_url"
                  :href="socialHref('website_url', profile.user.website_url)"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="inline-flex items-center gap-1.5 p-1.5 sm:px-2.5 sm:py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
                >
                  <UIcon
                    name="i-lucide-globe"
                    class="w-3.5 h-3.5"
                  />
                  <span class="hidden sm:inline">Website</span>
                </a>
              </div>
            </div>

            <!-- Badge de certificação (mesma linha do avatar) -->
            <div
              v-if="profile.exam_certifications?.length"
              class="shrink-0 -mt-16 hidden sm:flex items-center gap-3"
            >
              <NuxtLink
                v-for="ec in profile.exam_certifications"
                :key="ec.code"
                :to="`/certificados/${ec.code}`"
                :title="`${ec.certification_title} (${ec.abbreviation})`"
                class="group"
              >
                <img
                  :src="ec.badge_image_url ?? undefined"
                  :alt="ec.abbreviation"
                  class="w-28 h-28 lg:w-32 lg:h-32 object-contain drop-shadow-2xl transition-transform group-hover:scale-105"
                >
              </NuxtLink>
            </div>
          </div>

          <!-- Stats grid -->
          <div class="grid gap-4 grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 mb-10">
            <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md text-center">
              <p class="text-2xl font-extrabold tracking-tight text-white tabular-nums">
                {{ profile.user.total_xp.toLocaleString('pt-BR') }}
              </p>
              <p class="text-[10.5px] font-bold tracking-widest uppercase text-white/42 mt-1">
                XP total
              </p>
            </div>
            <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md text-center">
              <p class="text-2xl font-extrabold tracking-tight text-white tabular-nums">
                {{ profile.stats.lessons_completed }}
              </p>
              <p class="text-[10.5px] font-bold tracking-widest uppercase text-white/42 mt-1">
                Aulas
              </p>
            </div>
            <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md text-center">
              <p class="text-2xl font-extrabold tracking-tight text-white tabular-nums">
                {{ profile.stats.paths_completed }}
              </p>
              <p class="text-[10.5px] font-bold tracking-widest uppercase text-white/42 mt-1">
                Trilhas
              </p>
            </div>
            <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md text-center">
              <p class="text-2xl font-extrabold tracking-tight text-white tabular-nums">
                {{ profile.stats.certificates }}
              </p>
              <p class="text-[10.5px] font-bold tracking-widest uppercase text-white/42 mt-1">
                Certificados
              </p>
            </div>
            <div class="hidden sm:block p-5 bg-white/[0.03] border border-white/[0.08] rounded-md text-center">
              <p class="text-2xl font-extrabold tracking-tight text-white tabular-nums">
                {{ profile.stats.current_streak }}
                <span class="text-sm">dias</span>
              </p>
              <p class="text-[10.5px] font-bold tracking-widest uppercase text-white/42 mt-1">
                Streak
              </p>
            </div>
          </div>

          <!-- Activity Heatmap -->
          <section class="mb-10">
            <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-4">
              Atividade
            </p>
            <div class="p-6 bg-white/[0.03] border border-white/[0.08] rounded-md">
              <ActivityHeatmap :activity="profile.activity" />
            </div>
          </section>

          <!-- Paths -->
          <section
            v-if="profile.paths.length"
            class="mb-10"
          >
            <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-4">
              Trilhas
            </p>
            <div class="flex flex-col gap-3">
              <div
                v-for="path in profile.paths"
                :key="path.slug"
                class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md"
              >
                <div class="flex items-center justify-between mb-3">
                  <div>
                    <p class="text-sm font-bold text-white">
                      {{ path.title }}
                    </p>
                    <p class="text-xs text-neutral-500 mt-0.5">
                      {{ path.completed_lessons }} / {{ path.total_lessons }} aulas
                    </p>
                  </div>
                  <span
                    :class="[
                      'text-[10px] font-bold tracking-widest uppercase px-2 py-0.5 rounded',
                      path.status === 'completed'
                        ? 'bg-emerald-500/10 text-emerald-400'
                        : 'bg-blue-500/10 text-blue-400'
                    ]"
                  >
                    {{ path.status === 'completed' ? 'Concluída' : 'Em progresso' }}
                  </span>
                </div>
                <div class="w-full h-2 bg-[#1a1a1a] rounded-full overflow-hidden">
                  <div
                    class="h-full rounded-full transition-all duration-500"
                    :class="path.status === 'completed' ? 'bg-emerald-500' : 'bg-blue-500'"
                    :style="{ width: `${path.progress_percent}%` }"
                  />
                </div>
                <p class="text-[10.5px] text-white/30 mt-1.5 text-right tabular-nums">
                  {{ path.progress_percent }}%
                </p>
              </div>
            </div>
          </section>

          <!-- Exam Certifications (ECWP) -->
          <section
            v-if="profile.exam_certifications?.length"
            class="mb-10"
          >
            <p class="text-xs font-bold tracking-widest uppercase text-amber-400/60 mb-4">
              Certificacoes profissionais
            </p>
            <div class="flex flex-col gap-3">
              <NuxtLink
                v-for="ec in profile.exam_certifications"
                :key="ec.code"
                :to="`/certificados/${ec.code}`"
                class="flex items-center gap-4 p-5 rounded-md hover:border-amber-500/25 transition-colors"
                style="background: radial-gradient(120% 85% at 12% 0%, rgba(245,158,11,0.06), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(245,158,11,0.15);"
              >
                <img
                  v-if="ec.badge_image_url"
                  :src="ec.badge_image_url"
                  :alt="ec.abbreviation"
                  class="w-16 h-16 object-contain shrink-0"
                  loading="lazy"
                >
                <div
                  v-else
                  class="w-11 h-11 rounded-lg bg-amber-500/10 border border-amber-500/20 flex items-center justify-center shrink-0"
                >
                  <UIcon
                    name="i-lucide-shield-check"
                    class="w-5 h-5 text-amber-400"
                  />
                </div>
                <div class="flex-1 min-w-0">
                  <div class="flex items-center gap-2">
                    <p class="text-sm font-bold text-white">
                      {{ ec.certification_title }}
                    </p>
                    <span class="text-[10px] font-bold tracking-widest uppercase text-amber-400 px-1.5 py-0.5 rounded bg-amber-500/10">
                      {{ ec.abbreviation }}
                    </span>
                  </div>
                  <p class="text-xs text-neutral-500 font-mono mt-1">
                    {{ ec.code }}
                  </p>
                </div>
                <span class="text-xs text-neutral-500 tabular-nums shrink-0">{{ formatDate(ec.issued_at) }}</span>
              </NuxtLink>
            </div>
          </section>

          <!-- Path Certificates -->
          <section
            v-if="profile.certificates.length"
            class="mb-10"
          >
            <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-4">
              Certificados de trilha
            </p>
            <div class="flex flex-col gap-2">
              <NuxtLink
                v-for="cert in profile.certificates"
                :key="cert.code"
                :to="`/certificados/${cert.code}`"
                class="flex items-center gap-4 p-4 bg-white/[0.03] border border-white/[0.08] rounded-md hover:bg-white/[0.05] hover:border-white/[0.12] transition-colors"
              >
                <div class="w-10 h-10 rounded-lg bg-white/[0.04] border border-white/[0.08] flex items-center justify-center shrink-0">
                  <UIcon
                    name="i-lucide-book-check"
                    class="w-5 h-5 text-white/30"
                  />
                </div>
                <div class="flex-1 min-w-0">
                  <p class="text-sm font-bold text-white">
                    {{ cert.path_title }}
                  </p>
                  <p class="text-xs text-neutral-500 font-mono mt-1">
                    {{ cert.code }}
                  </p>
                </div>
                <span class="text-xs text-neutral-500 tabular-nums shrink-0">{{ formatDate(cert.issued_at) }}</span>
              </NuxtLink>
            </div>
          </section>
        </template>
      </div>
    </div>
  </div>
</template>
