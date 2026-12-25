<script setup lang="ts">
// Orquestrador do LAB REAL. Escolhe a apresentacao conforme o viewport, igual ao
// WebLabRunner:
// - desktop (>= 1024px, sem toque): RealLabDesktop - mini PC retro com janelas.
// - telas estreitas/toque: RealLabStacked - cartoes empilhados.
// Deve ser montado dentro de <ClientOnly> (depende de xterm/WebSocket/matchMedia).
import { computed } from 'vue'
import { useMediaQuery } from '~/composables/useMediaQuery'

interface LabFrontMatter {
  lab?: boolean
  checklist?: string[]
  hints?: string[]
}

const props = defineProps<{
  lessonHashid: string
  labType?: string
  frontMatter?: LabFrontMatter
}>()

const isNarrow = useMediaQuery('(max-width: 1023px)')
const isCoarse = useMediaQuery('(pointer: coarse)')
const compact = computed(() => isNarrow.value || isCoarse.value)
</script>

<template>
  <RealLabStacked
    v-if="compact"
    :lesson-hashid="props.lessonHashid"
    :lab-type="props.labType"
    :front-matter="props.frontMatter"
  />
  <RealLabDesktop
    v-else
    :lesson-hashid="props.lessonHashid"
    :lab-type="props.labType"
    :front-matter="props.frontMatter"
  />
</template>
