<script setup lang="ts">
import type { ProgressPeriod } from '~/types/progress'

interface PeriodOption {
  key: ProgressPeriod
  label: string
}

const options: PeriodOption[] = [
  { key: 'week', label: 'Semana' },
  { key: 'month', label: 'Mês' },
  { key: 'total', label: 'Total' }
]

defineProps<{
  modelValue: ProgressPeriod
}>()

const emit = defineEmits<{ 'update:modelValue': [value: ProgressPeriod] }>()

function select(value: ProgressPeriod) {
  emit('update:modelValue', value)
}
</script>

<template>
  <div
    role="tablist"
    aria-label="Período do resumo"
    class="inline-flex items-center gap-1 rounded-lg bg-ef-container-inset p-1"
  >
    <button
      v-for="option in options"
      :key="option.key"
      type="button"
      role="tab"
      :aria-selected="option.key === modelValue"
      class="rounded-md px-3 py-1.5 text-sm font-medium transition-colors"
      :class="option.key === modelValue
        ? 'bg-ef-container text-emerald-500 shadow-ef-xs'
        : 'text-ef-subdued hover:text-ef-secondary'"
      @click="select(option.key)"
    >
      {{ option.label }}
    </button>
  </div>
</template>
