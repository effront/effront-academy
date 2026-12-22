<script setup lang="ts">
// Barra de progresso linear token-based (trilho ef-track, fill emerald/ambar).
// Fonte unica para "0% -> 100%"; aposenta os aneis SVG inline com cores cruas.
const props = withDefaults(defineProps<{
  value: number
  tone?: 'success' | 'pending'
  showValue?: boolean
}>(), { tone: 'success', showValue: false })

const pct = computed(() => Math.min(100, Math.max(0, Math.round(props.value))))

const fillClass = computed(() =>
  props.tone === 'pending' ? 'bg-amber-500' : 'bg-emerald-500'
)
</script>

<template>
  <div class="w-full">
    <div
      v-if="showValue || $slots.label"
      class="flex items-center justify-between mb-1.5"
    >
      <div class="text-[11px] text-ef-subdued">
        <slot name="label" />
      </div>
      <span
        v-if="showValue"
        class="text-[11px] font-mono text-ef-secondary tabular-nums"
      >{{ pct }}%</span>
    </div>
    <div class="h-1.5 w-full rounded-full bg-ef-track overflow-hidden">
      <div
        class="h-full rounded-full transition-all duration-500"
        :class="fillClass"
        :style="{ width: pct + '%' }"
      />
    </div>
  </div>
</template>
