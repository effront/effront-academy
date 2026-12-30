<script setup lang="ts">
// Sua posicao: colocacao no ranking geral com destaque, mais nivel e XP total.
// Quando o usuario ainda nao somou XP, convida a comecar em vez de mostrar vazio.
import { computed } from 'vue'
import type { ProgressRanking } from '~/types/progress'

const props = defineProps<{
  ranking: ProgressRanking
}>()

const hasRank = computed(() => props.ranking.rank !== null)
const totalUsers = computed(() => props.ranking.total_users.toLocaleString('pt-BR'))
const totalXp = computed(() => props.ranking.total_xp.toLocaleString('pt-BR'))
</script>

<template>
  <EfCard pad="md">
    <h3 class="flex items-center gap-2 text-sm font-semibold text-ef-primary mb-4">
      <UIcon
        name="i-lucide-trophy"
        class="w-4 h-4 text-emerald-400"
      />
      Sua posição
    </h3>

    <template v-if="hasRank">
      <div class="flex items-baseline gap-2 mb-1">
        <span class="text-4xl font-bold text-ef-primary tabular-nums leading-none">
          #{{ ranking.rank }}
        </span>
        <span class="text-sm text-ef-subdued">de {{ totalUsers }}</span>
      </div>
      <p class="text-xs font-medium text-emerald-400 mb-4">
        top {{ ranking.top_percent }}%
      </p>

      <div class="flex items-center gap-4 pt-4 border-t border-ef-primary text-xs text-ef-subdued">
        <span class="inline-flex items-center gap-1.5">
          <UIcon
            name="i-lucide-star"
            class="w-3.5 h-3.5 text-ef-hint"
          />
          nível <span class="text-ef-secondary tabular-nums">{{ ranking.level }}</span>
        </span>
        <span class="inline-flex items-center gap-1.5">
          <UIcon
            name="i-lucide-zap"
            class="w-3.5 h-3.5 text-ef-hint"
          />
          <span class="text-ef-secondary tabular-nums">{{ totalXp }}</span> XP total
        </span>
      </div>
    </template>

    <EfEmptyState
      v-else
      icon="i-lucide-trophy"
      title="Comece a somar XP para entrar no ranking"
      description="Conclua aulas e passe nos quizzes para aparecer na classificação geral."
    />
  </EfCard>
</template>
