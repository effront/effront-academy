<script setup lang="ts">
// Orquestrador do WebLab. Escolhe a apresentacao conforme o viewport:
// - desktop (>= 1024px, sem ser toque): RetroDesktop - um mini PC retro onde
//   cada ferramenta e uma janela arrastavel.
// - telas estreitas/toque: WebLabStacked - layout empilhado legivel, sem
//   janelas arrastaveis (reusa VirtualBrowser + ProxyConsole).
// Deve ser montado dentro de <ClientOnly> (depende de iframe/postMessage/crypto
// e de matchMedia). O motor/seguranca do WebLab ficam intactos nos dois modos.
const props = defineProps<{
  slug: string
  lessonHashid?: string
}>()

const isNarrow = useMediaQuery('(max-width: 1023px)')
const isCoarse = useMediaQuery('(pointer: coarse)')
const compact = computed(() => isNarrow.value || isCoarse.value)
</script>

<template>
  <WebLabStacked
    v-if="compact"
    :slug="props.slug"
  />
  <RetroDesktop
    v-else
    :slug="props.slug"
    :lesson-hashid="props.lessonHashid"
  />
</template>
