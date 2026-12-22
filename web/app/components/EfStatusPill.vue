<script setup lang="ts">
// Pill de status on-system. Mantem o acento emerald do Effront e substitui o
// azul (blue-*) que nao existe no design system por ambar para "em progresso".
const props = withDefaults(defineProps<{
  tone?: 'success' | 'pending' | 'danger' | 'neutral'
  label: string
  icon?: string
  pulse?: boolean
  spin?: boolean
}>(), { tone: 'neutral', pulse: false, spin: false })

const toneClass = computed(() => {
  switch (props.tone) {
    case 'success': return 'text-emerald-400 bg-emerald-500/10 border-emerald-500/20'
    case 'pending': return 'text-amber-400 bg-amber-500/10 border-amber-500/20'
    case 'danger': return 'text-red-400 bg-red-500/10 border-red-500/20'
    default: return 'text-ef-subdued bg-ef-container border-ef-primary'
  }
})

const dotClass = computed(() => {
  switch (props.tone) {
    case 'success': return 'bg-emerald-400'
    case 'pending': return 'bg-amber-400'
    case 'danger': return 'bg-red-400'
    default: return 'bg-white/40'
  }
})
</script>

<template>
  <span
    class="inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full border text-[10px] font-semibold uppercase tracking-wider"
    :class="toneClass"
  >
    <UIcon
      v-if="icon"
      :name="icon"
      class="w-3 h-3"
      :class="spin ? 'animate-spin' : ''"
    />
    <span
      v-else
      class="w-1.5 h-1.5 rounded-full"
      :class="[dotClass, pulse ? 'animate-pulse' : '']"
    />
    {{ label }}
  </span>
</template>
