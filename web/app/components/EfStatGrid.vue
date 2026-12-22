<script setup lang="ts">
// Grid responsivo para EfStatBox. Mantem o espacamento consistente entre telas.
const props = withDefaults(defineProps<{
  cols?: 2 | 3 | 4
}>(), { cols: 2 })

const colsClass = computed(() => {
  switch (props.cols) {
    case 3: return 'grid-cols-2 sm:grid-cols-3'
    case 4: return 'grid-cols-2 sm:grid-cols-4'
    default: return 'grid-cols-2'
  }
})
</script>

<template>
  <div
    class="grid gap-3"
    :class="colsClass"
  >
    <slot />
  </div>
</template>
