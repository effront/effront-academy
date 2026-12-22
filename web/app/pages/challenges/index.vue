<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { fetchChallenges } = useChallenges()
const { difficultyMeta, difficulties } = useDifficulty()

const { data: challenges, status } = useAsyncData(
  'challenges',
  () => fetchChallenges(),
  { default: () => [], server: false }
)

const selectedDifficulty = ref<string | null>(null)
const freeOnly = ref(false)

const availableDifficulties = computed(() => {
  const present = new Set((challenges.value || []).map(c => difficultyMeta(c.difficulty).key))
  return difficulties.filter(d => present.has(d.key))
})

const filtered = computed(() => {
  let list = challenges.value || []
  if (selectedDifficulty.value) {
    list = list.filter(c => difficultyMeta(c.difficulty).key === selectedDifficulty.value)
  }
  if (freeOnly.value) {
    list = list.filter(c => c.is_free)
  }
  return list
})

useHead({ title: 'Challenges - Effront Academy' })
</script>

<template>
  <div class="py-16 px-6 ef-page-glow">
    <div class="max-w-5xl mx-auto">
      <!-- Header -->
      <div class="flex items-center gap-3 mb-2">
        <UIcon
          name="i-lucide-flag"
          class="w-6 h-6 text-white/50"
        />
        <h1 class="text-2xl font-bold tracking-tight text-white">
          Challenges
        </h1>
      </div>
      <p class="text-sm text-white/30 mb-8">
        Desafios rápidos e focados em uma única falha, sem VPN, capture a flag e ganhe XP.
      </p>

      <!-- Filtros -->
      <div class="flex flex-wrap items-center gap-2 mb-8">
        <button
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="!selectedDifficulty
            ? 'bg-white/[0.08] text-white border border-white/[0.12]'
            : 'text-white/35 border border-transparent hover:text-white/60'"
          @click="selectedDifficulty = null"
        >
          Todos
        </button>
        <button
          v-for="cfg in availableDifficulties"
          :key="cfg.key"
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="selectedDifficulty === cfg.key
            ? `${cfg.bg} ${cfg.text} border ${cfg.border}`
            : 'text-white/35 border border-transparent hover:text-white/60'"
          @click="selectedDifficulty = selectedDifficulty === cfg.key ? null : cfg.key"
        >
          {{ cfg.label }}
        </button>

        <div class="w-px h-5 bg-white/[0.08] mx-1" />

        <button
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="freeOnly
            ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
            : 'text-white/35 border border-transparent hover:text-white/60'"
          @click="freeOnly = !freeOnly"
        >
          Grátis
        </button>
      </div>

      <!-- Loading -->
      <div
        v-if="status === 'pending'"
        class="flex items-center justify-center py-20"
      >
        <UIcon
          name="i-lucide-loader-2"
          class="w-6 h-6 animate-spin text-white/20"
        />
      </div>

      <!-- Empty -->
      <div
        v-else-if="!filtered.length"
        class="rounded-xl border border-dashed border-white/[0.08] p-12 text-center"
      >
        <div class="w-16 h-16 rounded-2xl bg-white/[0.03] border border-white/[0.06] flex items-center justify-center mx-auto mb-5">
          <UIcon
            name="i-lucide-flag"
            class="w-8 h-8 text-white/15"
          />
        </div>
        <h3
          class="text-lg font-bold text-white mb-2"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Challenges em preparação
        </h3>
        <p class="text-sm text-white/35 max-w-md mx-auto leading-relaxed">
          Em breve você poderá capturar flags em desafios rápidos e focados, acompanhe para não perder os primeiros lançamentos.
        </p>
      </div>

      <!-- Grid -->
      <div
        v-else
        class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4"
      >
        <NuxtLink
          v-for="challenge in filtered"
          :key="challenge.slug"
          :to="`/challenges/${challenge.slug}`"
          class="ef-card ef-card-line group block overflow-hidden"
        >
          <div class="relative h-24 flex items-center justify-center overflow-hidden border-b border-white/[0.05]">
            <div
              class="absolute inset-0 opacity-70 transition-opacity duration-300 group-hover:opacity-100"
              :style="{ background: `radial-gradient(110% 120% at 50% 0%, ${difficultyMeta(challenge.difficulty).halo}, transparent 62%)` }"
            />
            <img
              v-if="challenge.image_url"
              :src="challenge.image_url"
              :alt="challenge.name"
              class="relative w-full h-full object-cover opacity-80 group-hover:opacity-100 transition-opacity"
            >
            <UIcon
              v-else
              name="i-lucide-flag"
              class="relative w-7 h-7"
              :class="difficultyMeta(challenge.difficulty).text"
            />

            <span
              class="absolute top-2 left-2 text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border backdrop-blur-sm"
              :class="[difficultyMeta(challenge.difficulty).text, difficultyMeta(challenge.difficulty).bg, difficultyMeta(challenge.difficulty).border]"
            >{{ difficultyMeta(challenge.difficulty).label }}</span>

            <span
              v-if="challenge.is_free"
              class="absolute top-2 right-2 text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 backdrop-blur-sm"
            >Grátis</span>
          </div>

          <div class="p-4">
            <h3 class="text-sm font-bold text-white mb-2 group-hover:text-white/90 transition-colors truncate">
              {{ challenge.name }}
            </h3>
            <div class="flex items-center justify-between">
              <span class="text-[10px] font-medium px-1.5 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/45">
                {{ challenge.category }}
              </span>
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
            </div>
          </div>
        </NuxtLink>
      </div>
    </div>
  </div>
</template>
