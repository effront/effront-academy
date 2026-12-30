<script setup lang="ts">
// Acerto em quizzes: taxa geral no topo e o detalhamento por trilha logo abaixo,
// cada trilha com a barra de acerto. Estado vazio honesto quando nao ha respostas.
import { computed } from 'vue'
import type { ProgressQuizzes, ProgressQuizByPath } from '~/types/progress'

const props = defineProps<{
  quizzes: ProgressQuizzes
}>()

const overallLabel = computed(() => {
  const rate = props.quizzes.pass_rate
  if (rate === null) return '-'
  return `${Math.round(rate * 100)}%`
})

const paths = computed<ProgressQuizByPath[]>(() =>
  [...props.quizzes.by_path].sort((a, b) => b.attempts - a.attempts)
)

const isEmpty = computed(() =>
  props.quizzes.by_path.length === 0 && props.quizzes.attempts_in_period === 0
)

function ratePct(rate: number | null): number {
  return rate === null ? 0 : Math.round(rate * 100)
}
</script>

<template>
  <EfCard pad="md">
    <h3 class="text-sm font-semibold text-ef-primary mb-4">
      Acerto em quizzes
    </h3>

    <EfEmptyState
      v-if="isEmpty"
      icon="i-lucide-circle-help"
      title="Você ainda não respondeu quizzes"
      description="Responda os quizzes das trilhas para acompanhar seu acerto aqui."
    />

    <template v-else>
      <div class="flex items-baseline gap-2 mb-5">
        <span class="text-3xl font-bold text-ef-primary tabular-nums leading-none">
          {{ overallLabel }}
        </span>
        <span class="text-xs text-ef-subdued">de acerto geral</span>
      </div>

      <ul
        v-if="paths.length"
        class="space-y-3"
      >
        <li
          v-for="path in paths"
          :key="path.slug"
        >
          <div class="flex items-center justify-between gap-3 mb-1.5">
            <span class="text-xs text-ef-secondary truncate">{{ path.title }}</span>
            <span
              v-if="path.pass_rate === null"
              class="text-[11px] text-ef-hint shrink-0"
            >
              sem dados
            </span>
          </div>
          <EfProgressBar
            v-if="path.pass_rate !== null"
            :value="ratePct(path.pass_rate)"
            tone="success"
            show-value
          />
        </li>
      </ul>
    </template>
  </EfCard>
</template>
