<script setup lang="ts">
// App do desktop que envolve o ProxyRepeater. Reenvia requisicoes pelo mesmo
// VirtualServer (funcao send do runner), sem reescrever o motor.
import type { TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

defineProps<{
  history: TranscriptEntry[]
  send: (req: VirtualRequest) => VirtualResponse | null
  host: string
}>()
</script>

<template>
  <ProxyRepeater
    :history="history"
    :send="send"
    :host="host"
  />
</template>
