<script setup lang="ts">
const props = defineProps<{
  name: string
  size?: string
}>()

const src = computed(() => `/icons/${props.name}.svg`)
const sizeClass = computed(() => props.size || 'w-4 h-4')
</script>

<template>
  <img
    :src="src"
    :alt="name"
    :class="[sizeClass, 'svg-icon']"
  >
</template>

<style scoped>
.svg-icon {
  filter: invert(1);
  opacity: 0.85;
}
</style>
