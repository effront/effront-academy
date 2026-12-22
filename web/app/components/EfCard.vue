<script setup lang="ts">
// Superficie padrao do Effront: preto + overlay de branco (nunca hex externo).
// `interactive` usa o utilitario .ef-card (gradiente + lift no hover), para
// cards clicaveis; o default e uma superficie estatica para blocos de conteudo.
const props = withDefaults(defineProps<{
  interactive?: boolean
  line?: boolean
  pad?: 'none' | 'sm' | 'md' | 'lg'
}>(), { interactive: false, line: false, pad: 'md' })

const padClass = computed(() => {
  switch (props.pad) {
    case 'none': return ''
    case 'sm': return 'p-4'
    case 'lg': return 'p-6'
    default: return 'p-5'
  }
})

const surfaceClass = computed(() =>
  props.interactive ? 'ef-card' : 'border border-ef-primary bg-ef-container'
)
</script>

<template>
  <div
    class="relative overflow-hidden rounded-xl"
    :class="[surfaceClass, line ? 'ef-card-line' : '', padClass]"
  >
    <slot />
  </div>
</template>
