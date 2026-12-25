<script setup lang="ts">
// App do desktop que envolve o ProxyComparer (diff por linha de respostas).
import type { TranscriptEntry } from '~/lib/weblab/types'

defineProps<{
  history: TranscriptEntry[]
  seedId?: string
}>()
</script>

<template>
  <ProxyComparer
    :history="history"
    :seed-id="seedId"
  />
</template>
