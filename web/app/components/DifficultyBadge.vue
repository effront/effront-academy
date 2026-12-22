<script setup lang="ts">
// Badge de dificuldade unico, consome o useDifficulty (fonte de verdade da
// paleta por nivel). Reaproveitado em LabCard, labs/[id], listas e challenges.
const props = defineProps<{ difficulty?: string | null }>()

const { difficultyMeta } = useDifficulty()
const meta = computed(() => difficultyMeta(props.difficulty))
</script>

<template>
  <span
    class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border"
    :class="[meta.text, meta.bg, meta.border]"
  >{{ meta.label }}</span>
</template>
