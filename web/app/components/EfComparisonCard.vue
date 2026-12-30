<script setup lang="ts">
// Resumo do periodo: XP ganho com a comparacao vs periodo anterior em destaque,
// mais aulas concluidas e acerto em quizzes no periodo. So leitura do payload.
import { computed } from 'vue'
import type { ProgressXp, ProgressLessons, ProgressQuizzes } from '~/types/progress'

const props = defineProps<{
  xp: ProgressXp
  lessons: ProgressLessons
  quizzes: ProgressQuizzes
}>()

const xpInPeriod = computed(() => props.xp.in_period.toLocaleString('pt-BR'))

const comparison = computed(() => {
  const delta = props.xp.delta_pct
  if (delta === null) return null
  if (delta === 0) {
    return { label: 'estável vs período anterior', icon: 'i-lucide-minus', tone: 'text-ef-subdued' }
  }
  if (delta > 0) {
    return {
      label: `+${delta}% vs período anterior`,
      icon: 'i-lucide-trending-up',
      tone: 'text-emerald-400'
    }
  }
  return {
    label: `${delta}% vs período anterior`,
    icon: 'i-lucide-trending-down',
    tone: 'text-amber-400'
  }
})

const passRateLabel = computed(() => {
  const rate = props.quizzes.pass_rate
  if (rate === null) return '-'
  return `${Math.round(rate * 100)}%`
})
</script>

<template>
  <EfCard pad="md">
    <h3 class="text-sm font-semibold text-ef-primary mb-4">
      Resumo do período
    </h3>

    <div class="mb-5">
      <div class="flex items-baseline gap-2">
        <span class="text-3xl font-bold text-ef-primary tabular-nums leading-none">
          {{ xpInPeriod }}
        </span>
        <span class="text-xs text-ef-subdued">XP no período</span>
      </div>
      <p
        v-if="comparison"
        class="inline-flex items-center gap-1.5 mt-2 text-xs font-medium"
        :class="comparison.tone"
      >
        <UIcon
          :name="comparison.icon"
          class="w-3.5 h-3.5"
        />
        {{ comparison.label }}
      </p>
    </div>

    <EfStatGrid :cols="2">
      <EfStatBox label="Aulas concluídas">
        <span class="tabular-nums">{{ lessons.completed_in_period }}</span>
      </EfStatBox>
      <EfStatBox label="Acerto em quizzes">
        <span class="tabular-nums">{{ passRateLabel }}</span>
      </EfStatBox>
    </EfStatGrid>
  </EfCard>
</template>
