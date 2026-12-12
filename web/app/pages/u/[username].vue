<script setup lang="ts">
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

interface ProfileData {
  user: {
    username: string
    name: string
    avatar_url: string | null
    bio: string | null
    created_at: string
    total_xp: number
    level: number
    github_url: string | null
    linkedin_url: string | null
    twitter_url: string | null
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
}

const { data: profile, error } = await useAsyncData(
  `profile-${route.params.username}`,
  () => $api<ProfileData>(`/v1/u/${route.params.username}`)
)

function memberSince(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR', { month: 'long', year: 'numeric' })
}

const socialPrefixes: Record<string, string> = {
  github_url: 'https://github.com/',
  linkedin_url: 'https://linkedin.com/in/',
  twitter_url: 'https://x.com/'
}

function socialHref(key: string, value: string | null | undefined): string {
  if (!value) return ''
  if (value.startsWith('http://') || value.startsWith('https://')) return value
  const prefix = socialPrefixes[key]
  if (prefix) return prefix + value.replace(/^@/, '')
  return 'https://' + value
}

const hasSocials = computed(() =>
  !!(profile.value?.user.github_url || profile.value?.user.linkedin_url || profile.value?.user.twitter_url || profile.value?.user.website_url)
)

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

useHead({
  title: profile.value?.user?.username
    ? `${profile.value.user.username} - Effront Academy`
    : 'Perfil - Effront Academy'
})
</script>

<template>
  <div class="py-16 px-6">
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
        <div class="flex items-start gap-6 mb-10">
          <div
            class="w-20 h-20 rounded-full bg-[#1a1a1a] border border-[#2a2a2a] flex items-center justify-center text-2xl font-bold text-white/60 shrink-0"
          >
            <img
              v-if="profile.user.avatar_url"
              :src="profile.user.avatar_url"
              :alt="profile.user.username"
              class="w-full h-full rounded-full object-cover"
            >
            <span v-else>{{ profile.user.name?.charAt(0)?.toUpperCase() || '?' }}</span>
          </div>

          <div class="flex-1 min-w-0">
            <h1 class="text-2xl font-bold tracking-tight text-white">
              {{ profile.user.username }}
            </h1>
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
              <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-500/10 text-emerald-400 text-[11px] font-bold tracking-wide uppercase">
                Lv. {{ profile.user.level }} - {{ levelTitle(profile.user.level) }}
              </span>
              <span class="text-[10.5px] text-white/30">
                Membro desde {{ memberSince(profile.user.created_at) }}
              </span>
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
                class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
              >
                <UIcon
                  name="i-lucide-github"
                  class="w-3.5 h-3.5"
                />
                GitHub
              </a>
              <a
                v-if="profile.user.linkedin_url"
                :href="socialHref('linkedin_url', profile.user.linkedin_url)"
                target="_blank"
                rel="noopener noreferrer"
                class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
              >
                <UIcon
                  name="i-lucide-linkedin"
                  class="w-3.5 h-3.5"
                />
                LinkedIn
              </a>
              <a
                v-if="profile.user.twitter_url"
                :href="socialHref('twitter_url', profile.user.twitter_url)"
                target="_blank"
                rel="noopener noreferrer"
                class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
              >
                <UIcon
                  name="i-lucide-twitter"
                  class="w-3.5 h-3.5"
                />
                X
              </a>
              <a
                v-if="profile.user.website_url"
                :href="socialHref('website_url', profile.user.website_url)"
                target="_blank"
                rel="noopener noreferrer"
                class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-white/[0.04] border border-white/[0.08] text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-colors text-[10px] font-bold"
              >
                <UIcon
                  name="i-lucide-globe"
                  class="w-3.5 h-3.5"
                />
                Website
              </a>
            </div>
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
          <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md text-center">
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

        <!-- Certificates -->
        <section
          v-if="profile.certificates.length"
          class="mb-10"
        >
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-4">
            Certificados
          </p>
          <div class="flex flex-col gap-2">
            <div
              v-for="cert in profile.certificates"
              :key="cert.code"
              class="flex items-center justify-between p-4 bg-white/[0.03] border border-white/[0.08] rounded-md"
            >
              <div>
                <p class="text-sm font-bold text-white">
                  {{ cert.path_title }}
                </p>
                <p class="text-xs text-neutral-500 font-mono mt-1">
                  {{ cert.code }}
                </p>
              </div>
              <span class="text-xs text-neutral-500 tabular-nums">{{ formatDate(cert.issued_at) }}</span>
            </div>
          </div>
        </section>
      </template>
    </div>
  </div>
</template>
