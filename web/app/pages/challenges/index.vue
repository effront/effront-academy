<script setup lang="ts">
import { usePayloadCache } from '~/composables/usePayloadCache'

const payloadCache = usePayloadCache()

definePageMeta({ middleware: 'auth' })

const { fetchChallenges } = useChallenges()
const { difficultyMeta, difficulties } = useDifficulty()

const { data: challenges, status } = useAsyncData(
  'challenges',
  () => fetchChallenges(),
  { default: () => [], server: false, getCachedData: payloadCache }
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
          class="w-6 h-6 text-ef-secondary"
        />
        <h1 class="text-2xl font-bold tracking-tight text-ef-primary">
          Challenges
        </h1>
      </div>
      <p class="text-sm text-ef-subdued mb-8">
        Desafios rápidos e focados em uma única falha, sem VPN, capture a flag e ganhe XP.
      </p>

      <!-- Filtros -->
      <div class="flex flex-wrap items-center gap-2 mb-8">
        <button
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="!selectedDifficulty
            ? 'bg-ef-container text-ef-primary border border-ef-emphasis'
            : 'text-ef-hint border border-transparent hover:text-ef-secondary'"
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
            : 'text-ef-hint border border-transparent hover:text-ef-secondary'"
          @click="selectedDifficulty = selectedDifficulty === cfg.key ? null : cfg.key"
        >
          {{ cfg.label }}
        </button>

        <div class="w-px h-5 bg-ef-emphasis mx-1" />

        <button
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="freeOnly
            ? 'bg-emerald-500/10 text-emerald-400 border border-emerald-500/20'
            : 'text-ef-hint border border-transparent hover:text-ef-secondary'"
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
          class="w-6 h-6 animate-spin text-ef-hint"
        />
      </div>

      <!-- Vazio: filtro sem resultado ou catálogo ainda sem challenges -->
      <div v-else-if="!filtered.length">
        <EfEmptyState
          v-if="selectedDifficulty || freeOnly"
          icon="i-lucide-filter-x"
          title="Nenhum challenge com esse filtro"
          description="Não há desafios que batam com os filtros atuais, limpe os filtros para ver todos."
        >
          <template #action>
            <button
              class="px-3 py-1.5 rounded-lg text-xs font-bold bg-ef-container text-ef-primary border border-ef-emphasis hover:bg-ef-container-hover transition-colors"
              @click="selectedDifficulty = null; freeOnly = false"
            >
              Limpar filtros
            </button>
          </template>
        </EfEmptyState>
        <EfEmptyState
          v-else
          icon="i-lucide-flag"
          title="Catálogo em expansão"
          description="Novos desafios entram no catálogo com frequência, volte em breve para capturar as primeiras flags."
        />
      </div>

      <!-- Grid -->
      <div
        v-else
        class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4"
      >
        <ChallengeCard
          v-for="challenge in filtered"
          :key="challenge.slug"
          :challenge="challenge"
        />
      </div>
    </div>
  </div>
</template>
