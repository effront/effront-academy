<script setup lang="ts">
// Tag/skill/tecnologia/categoria no padrao Effront. Substitui os varios chips
// inline com bg-white/[0.03] + border-white/[0.08] espalhados pelas telas.
const props = withDefaults(defineProps<{
  mono?: boolean
}>(), { mono: false })

const styleClass = computed(() =>
  props.mono
    ? 'font-mono text-ef-subdued'
    : 'uppercase tracking-wider text-ef-hint font-bold'
)
</script>

<template>
  <span
    class="inline-flex items-center gap-1 px-2 py-1 rounded border border-ef-primary bg-ef-container text-[10px]"
    :class="styleClass"
  >
    <slot />
  </span>
</template>
