<script setup lang="ts">
const { $api } = useApi()
const { user, isLoggedIn } = useAuth()

const serverError = ref(false)

interface RankEntry {
  id: string
  name: string
  username: string
  avatar_url: string | null
  total_xp: number
  level: number
  rank: number
}

interface MyRank {
  rank: number | null
  total_xp: number
  level: number
  total_users: number
  percentile: number
  top_percent: number
}

const periods = [
  { key: 'all_time', label: 'Geral' },
  { key: 'monthly', label: 'Mensal' },
  { key: 'weekly', label: 'Semanal' }
] as const

type Period = typeof periods[number]['key']

const activePeriod = ref<Period>('all_time')
const searchQuery = ref('')

const { data: ranking } = useAsyncData(
  'ranking',
  () => $api<RankEntry[]>(`/v1/ranking?period=${activePeriod.value}`).catch((e: unknown) => {
    const err = e as { status?: number, statusCode?: number }
    const status = err?.status || err?.statusCode || 0
    if (status >= 500 || status === 0) serverError.value = true
    return []
  }),
  { default: () => [], watch: [activePeriod], server: false }
)

// Chave distinta do dashboard (que usa 'my-rank' sem periodo): aqui o my-rank
// varia por periodo, entao compartilhar a chave contaminava os dois.
const { data: myRank } = useAsyncData(
  'ranking-my-rank',
  () => isLoggedIn.value
    ? $api<MyRank>(`/v1/ranking/me?period=${activePeriod.value}`).catch(() => null)
    : Promise.resolve(null),
  { default: () => null, watch: [activePeriod], server: false }
)

function switchPeriod(period: Period) {
  activePeriod.value = period
}

const topThree = computed(() => (ranking.value || []).slice(0, 3))
const tableEntries = computed(() => {
  const entries = (ranking.value || []).slice(3)
  if (!searchQuery.value.trim()) return entries
  const q = searchQuery.value.toLowerCase()
  return entries.filter(e =>
    (e.name || '').toLowerCase().includes(q)
    || (e.username || '').toLowerCase().includes(q)
  )
})

const podiumOrder = computed((): RankEntry[] => {
  const t = topThree.value
  if (t.length < 3) return t
  return [t[1]!, t[0]!, t[2]!]
})

function isMe(entry: RankEntry) {
  if (!isLoggedIn.value || !user.value) return false
  return entry.id === user.value.id
}

function getInitials(name: string | null, username: string | null) {
  const display = name || username || 'A'
  return display.charAt(0).toUpperCase()
}

const medalStyles: Record<number, { ring: string, bg: string, size: string, numSize: string, crown: boolean, offset: string }> = {
  1: { ring: 'ring-yellow-500/50', bg: 'bg-gradient-to-b from-yellow-500/20 to-yellow-600/10', size: 'w-20 h-20', numSize: 'text-3xl', crown: true, offset: '' },
  2: { ring: 'ring-neutral-400/40', bg: 'bg-gradient-to-b from-neutral-400/15 to-neutral-500/5', size: 'w-16 h-16', numSize: 'text-2xl', crown: false, offset: 'pt-6' },
  3: { ring: 'ring-amber-600/30', bg: 'bg-gradient-to-b from-amber-600/15 to-amber-700/5', size: 'w-14 h-14', numSize: 'text-xl', crown: false, offset: 'pt-10' }
}

const medalTextColor: Record<number, string> = {
  1: 'text-yellow-400',
  2: 'text-neutral-300',
  3: 'text-amber-500'
}

function formatXp(xp: number) {
  if (xp >= 10000) return `${(xp / 1000).toFixed(1)}k`
  return xp.toLocaleString('pt-BR')
}
</script>

<template>
  <div class="min-h-screen">
    <!-- Hero -->
    <div class="relative overflow-hidden border-b border-white/[0.06]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_top,_rgba(234,179,8,0.03)_0%,transparent_60%)]" />
      <div class="relative max-w-5xl mx-auto px-6 pt-10 pb-8">
        <div class="flex flex-col sm:flex-row sm:items-end sm:justify-between gap-4">
          <div>
            <div class="flex items-center gap-3 mb-2">
              <h1
                class="text-2xl font-extrabold tracking-tight text-white"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                Leaderboard
              </h1>
            </div>
            <p class="text-sm text-white/35">
              Classificacao dos alunos por XP acumulado
            </p>
          </div>

          <!-- My stats card (authenticated) -->
          <div
            v-if="isLoggedIn && myRank?.rank"
            class="flex items-center gap-4 px-5 py-3 rounded-xl border border-white/[0.08] bg-white/[0.02]"
          >
            <div class="text-center">
              <p class="text-2xl font-extrabold text-white tabular-nums">
                #{{ myRank.rank }}
              </p>
              <p class="text-[9px] text-white/25 uppercase tracking-wider">
                Posicao
              </p>
            </div>
            <div class="w-px h-10 bg-white/[0.08]" />
            <div class="text-center">
              <p class="text-2xl font-extrabold text-yellow-400 tabular-nums">
                {{ myRank.top_percent }}%
              </p>
              <p class="text-[9px] text-white/25 uppercase tracking-wider">
                Top
              </p>
            </div>
            <div class="w-px h-10 bg-white/[0.08]" />
            <div class="text-center">
              <p class="text-2xl font-extrabold text-white tabular-nums">
                {{ formatXp(myRank.total_xp) }}
              </p>
              <p class="text-[9px] text-white/25 uppercase tracking-wider">
                XP
              </p>
            </div>
          </div>
        </div>

        <!-- Period tabs -->
        <div class="flex items-center gap-1 mt-6">
          <button
            v-for="p in periods"
            :key="p.key"
            class="px-4 py-1.5 rounded-lg text-xs font-medium transition-all"
            :class="activePeriod === p.key
              ? 'bg-white/[0.08] text-white'
              : 'text-white/30 hover:text-white/50 hover:bg-white/[0.03]'"
            @click="switchPeriod(p.key)"
          >
            {{ p.label }}
          </button>
        </div>
      </div>
    </div>

    <div class="max-w-5xl mx-auto px-6 py-8">
      <!-- Server error -->
      <div
        v-if="serverError"
        class="mb-6 p-4 rounded-lg border border-red-500/20 bg-red-500/5 flex items-center gap-3"
      >
        <UIcon
          name="i-lucide-wifi-off"
          class="w-5 h-5 text-red-400 shrink-0"
        />
        <p class="text-sm text-red-300">
          Servidor indisponivel, tente novamente em instantes
        </p>
      </div>

      <!-- Podium (top 3) -->
      <div
        v-if="topThree.length >= 3"
        class="mb-10"
      >
        <div class="grid grid-cols-3 gap-3 max-w-xl mx-auto">
          <div
            v-for="entry in podiumOrder"
            :key="entry.id"
            class="flex flex-col items-center"
            :class="medalStyles[entry.rank]?.offset"
          >
            <!-- Crown for #1 -->
            <UIcon
              v-if="medalStyles[entry.rank]?.crown"
              name="i-lucide-crown"
              class="w-6 h-6 text-yellow-400 mb-1.5"
            />

            <!-- Avatar -->
            <NuxtLink
              v-if="entry.username"
              :to="`/u/${entry.username}`"
              class="rounded-full ring-2 overflow-hidden flex items-center justify-center mb-2 hover:ring-offset-2 hover:ring-offset-black transition-all"
              :class="[medalStyles[entry.rank]?.size, medalStyles[entry.rank]?.ring, medalStyles[entry.rank]?.bg]"
            >
              <img
                v-if="entry.avatar_url"
                :src="entry.avatar_url"
                :alt="entry.name || entry.username"
                class="w-full h-full object-cover"
              >
              <span
                v-else
                class="font-bold text-white/40"
                :class="medalStyles[entry.rank]?.numSize"
              >{{ getInitials(entry.name, entry.username) }}</span>
            </NuxtLink>

            <!-- Rank badge -->
            <div
              class="w-6 h-6 rounded-full flex items-center justify-center -mt-4 mb-1 border border-black/50"
              :class="entry.rank === 1 ? 'bg-yellow-500' : entry.rank === 2 ? 'bg-neutral-400' : 'bg-amber-600'"
            >
              <span class="text-[10px] font-extrabold text-black">{{ entry.rank }}</span>
            </div>

            <!-- Name -->
            <NuxtLink
              v-if="entry.username"
              :to="`/u/${entry.username}`"
              class="text-sm font-bold text-center truncate max-w-full px-1 hover:underline"
              :class="isMe(entry) ? 'text-yellow-300' : 'text-white'"
            >
              {{ entry.name || entry.username || 'Aluno' }}
              <span
                v-if="isMe(entry)"
                class="text-[9px] text-yellow-400/60"
              >(voce)</span>
            </NuxtLink>
            <p
              v-else
              class="text-sm font-bold text-center truncate max-w-full px-1"
              :class="isMe(entry) ? 'text-yellow-300' : 'text-white'"
            >
              {{ entry.name || 'Aluno' }}
            </p>

            <!-- Username -->
            <NuxtLink
              v-if="entry.username"
              :to="`/u/${entry.username}`"
              class="text-[10px] text-white/20 truncate max-w-full hover:text-white/40"
            >
              @{{ entry.username }}
            </NuxtLink>

            <!-- Level -->
            <p class="text-[10px] text-white/25 mt-0.5">
              Nivel {{ entry.level }}
            </p>

            <!-- XP -->
            <p
              class="text-sm font-bold mt-1 tabular-nums"
              :class="medalTextColor[entry.rank]"
            >
              {{ formatXp(entry.total_xp) }} XP
            </p>
          </div>
        </div>
      </div>

      <!-- Search -->
      <div class="flex items-center gap-3 mb-4">
        <div class="relative flex-1 max-w-xs">
          <UIcon
            name="i-lucide-search"
            class="absolute left-3 top-1/2 -translate-y-1/2 w-3.5 h-3.5 text-white/15"
          />
          <input
            v-model="searchQuery"
            type="text"
            placeholder="Buscar aluno..."
            class="w-full bg-white/[0.03] border border-white/[0.06] rounded-lg pl-9 pr-3 py-2 text-xs text-white placeholder-white/20 focus:outline-none focus:border-white/15 transition-all"
          >
        </div>
        <p class="text-[10px] text-white/15">
          {{ (ranking || []).length }} alunos classificados
        </p>
      </div>

      <!-- Table -->
      <div
        v-if="tableEntries.length"
        class="rounded-xl border border-white/[0.06] overflow-hidden"
      >
        <!-- Header -->
        <div class="flex items-center px-5 py-2.5 text-[9px] font-bold tracking-[0.2em] uppercase text-white/15 border-b border-white/[0.06] bg-white/[0.015]">
          <span class="w-14">#</span>
          <span class="flex-1">Aluno</span>
          <span class="w-20 text-right hidden sm:block">Nivel</span>
          <span class="w-28 text-right">XP</span>
        </div>

        <!-- Rows -->
        <div
          v-for="entry in tableEntries"
          :key="entry.id"
          class="flex items-center px-5 py-3 border-b border-white/[0.03] last:border-0 transition-colors"
          :class="isMe(entry) ? 'bg-yellow-500/[0.04] border-l-2 border-l-yellow-500/30' : 'hover:bg-white/[0.015]'"
        >
          <!-- Rank -->
          <span
            class="w-14 text-sm font-bold tabular-nums"
            :class="isMe(entry) ? 'text-yellow-400' : 'text-white/20'"
          >
            {{ entry.rank }}
          </span>

          <!-- User info -->
          <div class="flex-1 min-w-0 flex items-center gap-3">
            <NuxtLink
              v-if="entry.username"
              :to="`/u/${entry.username}`"
              class="w-8 h-8 rounded-full bg-white/[0.05] border border-white/[0.08] flex items-center justify-center shrink-0 overflow-hidden hover:border-white/20 transition-colors"
            >
              <img
                v-if="entry.avatar_url"
                :src="entry.avatar_url"
                alt=""
                class="w-full h-full object-cover"
              >
              <span
                v-else
                class="text-[10px] font-bold text-white/25"
              >{{ getInitials(entry.name, entry.username) }}</span>
            </NuxtLink>
            <div
              v-else
              class="w-8 h-8 rounded-full bg-white/[0.05] border border-white/[0.08] flex items-center justify-center shrink-0 overflow-hidden"
            >
              <span class="text-[10px] font-bold text-white/25">{{ getInitials(entry.name, entry.username) }}</span>
            </div>
            <div class="min-w-0">
              <NuxtLink
                v-if="entry.username"
                :to="`/u/${entry.username}`"
                class="text-sm font-semibold truncate block hover:underline"
                :class="isMe(entry) ? 'text-yellow-300' : 'text-white'"
              >
                {{ entry.name || entry.username || 'Aluno' }}
                <span
                  v-if="isMe(entry)"
                  class="text-[9px] text-yellow-400/50 ml-1"
                >(voce)</span>
              </NuxtLink>
              <p
                v-else
                class="text-sm font-semibold truncate"
                :class="isMe(entry) ? 'text-yellow-300' : 'text-white'"
              >
                {{ entry.name || 'Aluno' }}
              </p>
              <NuxtLink
                v-if="entry.username"
                :to="`/u/${entry.username}`"
                class="text-[10px] text-white/15 truncate block hover:text-white/30"
              >
                @{{ entry.username }}
              </NuxtLink>
            </div>
          </div>

          <!-- Level -->
          <div class="w-20 text-right hidden sm:block">
            <span class="text-xs text-white/25 tabular-nums">{{ entry.level }}</span>
          </div>

          <!-- XP -->
          <div class="w-28 text-right">
            <span
              class="text-sm font-bold tabular-nums"
              :class="isMe(entry) ? 'text-yellow-400' : 'text-white'"
            >
              {{ formatXp(entry.total_xp) }}
            </span>
            <span class="text-[10px] text-white/20 ml-0.5">XP</span>
          </div>
        </div>
      </div>

      <!-- Fallback for few users -->
      <div v-else-if="ranking?.length && topThree.length < 3">
        <div class="rounded-xl border border-white/[0.06] overflow-hidden">
          <div
            v-for="entry in ranking"
            :key="entry.id"
            class="flex items-center px-5 py-4 border-b border-white/[0.03] last:border-0"
            :class="isMe(entry) ? 'bg-yellow-500/[0.04]' : 'hover:bg-white/[0.015]'"
          >
            <span
              class="w-12 text-lg font-extrabold tabular-nums"
              :class="medalTextColor[entry.rank] || 'text-white/25'"
            >
              {{ entry.rank }}
            </span>
            <div class="flex-1 min-w-0 flex items-center gap-3">
              <NuxtLink
                v-if="entry.username"
                :to="`/u/${entry.username}`"
                class="w-9 h-9 rounded-full bg-white/[0.05] border border-white/[0.08] flex items-center justify-center shrink-0 overflow-hidden hover:border-white/20 transition-colors"
              >
                <img
                  v-if="entry.avatar_url"
                  :src="entry.avatar_url"
                  alt=""
                  class="w-full h-full object-cover"
                >
                <span
                  v-else
                  class="text-xs font-bold text-white/25"
                >{{ getInitials(entry.name, entry.username) }}</span>
              </NuxtLink>
              <div
                v-else
                class="w-9 h-9 rounded-full bg-white/[0.05] border border-white/[0.08] flex items-center justify-center shrink-0 overflow-hidden"
              >
                <span class="text-xs font-bold text-white/25">{{ getInitials(entry.name, entry.username) }}</span>
              </div>
              <div>
                <NuxtLink
                  v-if="entry.username"
                  :to="`/u/${entry.username}`"
                  class="text-sm font-bold text-white truncate block hover:underline"
                >
                  {{ entry.name || entry.username || 'Aluno' }}
                </NuxtLink>
                <p
                  v-else
                  class="text-sm font-bold text-white truncate"
                >
                  {{ entry.name || 'Aluno' }}
                </p>
                <p class="text-[10px] text-white/20">
                  Nivel {{ entry.level }}
                </p>
              </div>
            </div>
            <span class="text-sm font-bold text-white tabular-nums">{{ formatXp(entry.total_xp) }} XP</span>
          </div>
        </div>
      </div>

      <!-- Empty state -->
      <div
        v-if="!ranking?.length"
        class="rounded-xl border border-dashed border-white/[0.06] p-16 text-center"
      >
        <h3
          class="text-lg font-bold text-white/30 mb-2"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Nenhum aluno classificado
        </h3>
        <p class="text-sm text-white/20">
          Complete aulas para acumular XP e aparecer no ranking
        </p>
      </div>

      <!-- Search no results -->
      <div
        v-if="searchQuery && !tableEntries.length && ranking?.length"
        class="mt-4 text-center py-8"
      >
        <p class="text-sm text-white/20">
          Nenhum resultado para "{{ searchQuery }}"
        </p>
      </div>
    </div>
  </div>
</template>
