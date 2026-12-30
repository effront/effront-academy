<script setup lang="ts">
// Bloco do heatmap de atividade (12 semanas) pronto pra embutir em outro card.
// Nao e uma superficie propria: so o titulo + o grid do ActivityHeatmap, com um
// aria-label que resume o periodo pra leitores de tela (o grid em si e visual).
import { computed } from 'vue'
import type { ProgressActivity } from '~/types/progress'

const props = defineProps<{
  activity: ProgressActivity
}>()

// Object.values evita acesso por indice variavel em Record (Codacy). Tipamos o
// retorno como number[] porque o analisador nao resolve o alias ~/types e cairia
// em unknown, quebrando o template literal do aria-label.
const counts = computed<number[]>(() => Object.values(props.activity))
const activeDays = computed(() => counts.value.filter(n => n > 0).length)
const peak = computed(() => counts.value.reduce((max, n) => (n > max ? n : max), 0))

const ariaLabel = computed(() => {
  if (activeDays.value === 0) return '12 semanas, nenhum dia com atividade'
  const dias = activeDays.value === 1 ? '1 dia com atividade' : `${activeDays.value} dias com atividade`
  return `12 semanas, ${dias}, pico de ${peak.value} num dia`
})
</script>

<template>
  <div
    role="img"
    :aria-label="ariaLabel"
  >
    <p class="text-[11px] font-medium uppercase tracking-wider text-ef-hint mb-2">
      Atividade (12 semanas)
    </p>
    <ActivityHeatmap
      :activity="activity"
      :days="84"
    />
  </div>
</template>
