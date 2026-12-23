<script setup lang="ts">
// App do desktop que envolve o ProxyComparer (diff por linha de respostas).
import type { TranscriptEntry } from '~/lib/weblab/types'

defineProps<{ history: TranscriptEntry[] }>()
</script>

<template>
  <ProxyComparer :history="history" />
</template>
