<script setup lang="ts">
// App do desktop que envolve o VirtualBrowser (iframe sandbox). Nao altera o
// motor nem a seguranca: so repassa response/hostname/path e reemite navigate.
import type { VirtualResponse } from '~/lib/weblab/types'

defineProps<{
  response: VirtualResponse | null
  hostname: string
  path: string
}>()

const emit = defineEmits<{
  navigate: [payload: { method: string, path: string, body?: Record<string, string> }]
}>()
</script>

<template>
  <VirtualBrowser
    :response="response"
    :hostname="hostname"
    :path="path"
    @navigate="emit('navigate', $event)"
  />
</template>
