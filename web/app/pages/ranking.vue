<script setup lang="ts">
const { $api } = useApi()
const { user, isLoggedIn } = useAuth()

const serverError = ref(false)

interface RankEntry {
  id: string
  name: string
  email: string
  total_xp: number
  level: number
  rank: number
}

const { data: ranking } = await useAsyncData('ranking', () =>
  $api<RankEntry[]>('/v1/ranking').catch((e: unknown) => {
    const err = e as { status?: number, statusCode?: number }
    const status = err?.status || err?.statusCode || 0
    if (status >= 500 || status === 0) {
      serverError.value = true
    }
    return []
  }),
{ default: () => [] }
)

const myRank = computed(() => {
  if (!isLoggedIn.value || !user.value) return null
  return ranking.value?.find(r => r.email === user.value?.email)
})

const topThree = computed(() => (ranking.value || []).slice(0, 3))
const restRanking = computed(() => (ranking.value || []).slice(3))

const medalColors: Record<number, { bg: string, text: string, border: string, icon: string }> = {
  1: { bg: 'bg-yellow-500/10', text: 'text-yellow-400', border: 'border-yellow-500/30', icon: 'i-lucide-crown' },
  2: { bg: 'bg-neutral-400/10', text: 'text-neutral-300', border: 'border-neutral-400/30', icon: 'i-lucide-medal' },
  3: { bg: 'bg-amber-700/10', text: 'text-amber-500', border: 'border-amber-700/30', icon: 'i-lucide-medal' }
}
</script>

<template>
  <div class="min-h-screen">
    <!-- Hero -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_top,_rgba(255,255,255,0.02)_0%,transparent_60%)]" />
      <div class="relative max-w-4xl mx-auto px-6 pt-12 pb-10">
        <div class="flex items-center gap-3 mb-3">
          <div class="w-10 h-10 rounded-xl bg-yellow-500/10 border border-yellow-500/20 flex items-center justify-center">
            <UIcon
              name="i-lucide-trophy"
              class="w-5 h-5 text-yellow-400"
            />
          </div>
          <div>
            <h1
              class="text-3xl font-extrabold tracking-tight text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Ranking
            </h1>
            <p class="text-sm text-white/40">
              Classificação geral por XP acumulado
            </p>
          </div>
        </div>
      </div>
    </div>

    <div class="max-w-4xl mx-auto px-6 py-8">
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

      <!-- My position highlight -->
      <div
        v-if="myRank"
        class="mb-8 p-5 rounded-xl border border-white/10 bg-gradient-to-r from-white/[0.03] to-transparent flex items-center justify-between"
      >
        <div class="flex items-center gap-4">
          <div class="w-12 h-12 rounded-xl bg-white/5 border border-white/10 flex items-center justify-center">
            <span class="text-lg font-extrabold text-white tabular-nums">#{{ myRank.rank }}</span>
          </div>
          <div>
            <p class="text-sm font-bold text-white">
              Sua posição
            </p>
            <p class="text-xs text-white/30">
              Nível {{ myRank.level }} - {{ myRank.total_xp }} XP
            </p>
          </div>
        </div>
        <div class="flex items-center gap-2">
          <img
            src="/icons/gauge.svg"
            alt=""
            class="w-5 h-5 invert opacity-20"
          >
          <span class="text-xl font-extrabold text-white tabular-nums">{{ myRank.total_xp }}</span>
          <span class="text-xs text-white/30">XP</span>
        </div>
      </div>

      <!-- Top 3 podium -->
      <div
        v-if="topThree.length >= 3"
        class="grid grid-cols-3 gap-4 mb-10"
      >
        <!-- 2nd place -->
        <div class="flex flex-col items-center pt-8">
          <div
            class="w-16 h-16 rounded-2xl border-2 flex items-center justify-center mb-3"
            :class="`${medalColors[2]?.bg} ${medalColors[2]?.border}`"
          >
            <span
              class="text-2xl font-extrabold tabular-nums"
              :class="medalColors[2]?.text"
            >2</span>
          </div>
          <p class="text-sm font-bold text-white text-center truncate max-w-full">
            {{ topThree[1]?.name || 'Aluno' }}
          </p>
          <p class="text-xs text-white/30 mt-0.5">
            Nível {{ topThree[1]?.level }}
          </p>
          <p class="text-sm font-bold text-white/60 mt-1 tabular-nums">
            {{ topThree[1]?.total_xp }} XP
          </p>
        </div>

        <!-- 1st place -->
        <div class="flex flex-col items-center">
          <UIcon
            name="i-lucide-crown"
            class="w-6 h-6 text-yellow-400 mb-2"
          />
          <div
            class="w-20 h-20 rounded-2xl border-2 flex items-center justify-center mb-3"
            :class="`${medalColors[1]?.bg} ${medalColors[1]?.border}`"
          >
            <span
              class="text-3xl font-extrabold tabular-nums"
              :class="medalColors[1]?.text"
            >1</span>
          </div>
          <p class="text-sm font-bold text-white text-center truncate max-w-full">
            {{ topThree[0]?.name || 'Aluno' }}
          </p>
          <p class="text-xs text-white/30 mt-0.5">
            Nível {{ topThree[0]?.level }}
          </p>
          <p class="text-lg font-extrabold text-yellow-400 mt-1 tabular-nums">
            {{ topThree[0]?.total_xp }} XP
          </p>
        </div>

        <!-- 3rd place -->
        <div class="flex flex-col items-center pt-12">
          <div
            class="w-14 h-14 rounded-2xl border-2 flex items-center justify-center mb-3"
            :class="`${medalColors[3]?.bg} ${medalColors[3]?.border}`"
          >
            <span
              class="text-xl font-extrabold tabular-nums"
              :class="medalColors[3]?.text"
            >3</span>
          </div>
          <p class="text-sm font-bold text-white text-center truncate max-w-full">
            {{ topThree[2]?.name || 'Aluno' }}
          </p>
          <p class="text-xs text-white/30 mt-0.5">
            Nível {{ topThree[2]?.level }}
          </p>
          <p class="text-sm font-bold text-white/60 mt-1 tabular-nums">
            {{ topThree[2]?.total_xp }} XP
          </p>
        </div>
      </div>

      <!-- Rest of ranking -->
      <div
        v-if="restRanking.length"
        class="rounded-xl border border-white/[0.08] overflow-hidden"
      >
        <div class="flex items-center px-5 py-3 text-[10px] font-bold tracking-widest uppercase text-white/20 border-b border-white/[0.08] bg-white/[0.02]">
          <span class="w-12">#</span>
          <span class="flex-1">Aluno</span>
          <span class="w-16 text-right">Nível</span>
          <span class="w-24 text-right">XP</span>
        </div>

        <div
          v-for="entry in restRanking"
          :key="entry.id"
          class="flex items-center px-5 py-3.5 border-b border-[#0d0d0d] last:border-0 transition-colors"
          :class="entry.email === user?.email ? 'bg-white/[0.03]' : 'hover:bg-white/[0.02]'"
        >
          <span class="w-12 text-sm font-bold text-white/25 tabular-nums">{{ entry.rank }}</span>
          <div class="flex-1 min-w-0 flex items-center gap-3">
            <div class="w-8 h-8 rounded-lg bg-white/5 border border-white/[0.08] flex items-center justify-center shrink-0">
              <span class="text-[10px] font-bold text-white/30">{{ (entry.name ?? 'A')[0]?.toUpperCase() }}</span>
            </div>
            <div>
              <p class="text-sm font-bold text-white truncate">
                {{ entry.name || 'Aluno' }}
                <span
                  v-if="entry.email === user?.email"
                  class="text-[10px] text-white/25 ml-1"
                >(você)</span>
              </p>
            </div>
          </div>
          <span class="w-16 text-right text-xs text-white/30 tabular-nums">{{ entry.level }}</span>
          <span class="w-24 text-right text-sm font-bold text-white tabular-nums">{{ entry.total_xp }}</span>
        </div>
      </div>

      <!-- Fallback for few users (no podium) -->
      <div v-else-if="ranking?.length && topThree.length < 3">
        <div class="rounded-xl border border-white/[0.08] overflow-hidden">
          <div
            v-for="entry in ranking"
            :key="entry.id"
            class="flex items-center px-5 py-4 border-b border-[#0d0d0d] last:border-0"
          >
            <span
              class="w-12 text-lg font-extrabold tabular-nums"
              :class="medalColors[entry.rank]?.text || 'text-white/25'"
            >
              {{ entry.rank }}
            </span>
            <div class="flex-1 min-w-0">
              <p class="text-sm font-bold text-white truncate">
                {{ entry.name || 'Aluno' }}
              </p>
              <p class="text-[10px] text-white/25">
                Nível {{ entry.level }}
              </p>
            </div>
            <span class="text-sm font-bold text-white tabular-nums">{{ entry.total_xp }} XP</span>
          </div>
        </div>
      </div>

      <!-- Empty state -->
      <div
        v-else-if="!ranking?.length"
        class="rounded-xl border border-dashed border-white/[0.08] p-16 text-center"
      >
        <div class="w-16 h-16 rounded-2xl bg-white/5 border border-white/[0.08] flex items-center justify-center mx-auto mb-5">
          <UIcon
            name="i-lucide-trophy"
            class="w-8 h-8 text-white/15"
          />
        </div>
        <h3 class="text-lg font-bold text-white/40 mb-2">
          Ranking vazio
        </h3>
        <p class="text-sm text-white/40">
          Complete aulas para aparecer no ranking.
        </p>
      </div>
    </div>
  </div>
</template>
