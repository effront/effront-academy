<script setup lang="ts">
// Console do proxy didatico: abas Historico, Repeater, Decoder, Comparer e
// Intercept. Cada aba e um componente enxuto; este arquivo so troca de aba e
// repassa props/eventos. O motor nunca e reescrito: Repeater/Intercept usam a
// funcao send do runner (que roda no mesmo VirtualServer).
import type { TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

defineProps<{
  history: TranscriptEntry[]
  send: (req: VirtualRequest) => VirtualResponse | null
  host: string
  interceptEnabled: boolean
  pending: VirtualRequest | null
}>()

const emit = defineEmits<{
  'replay': [entry: TranscriptEntry]
  'toggle-intercept': [value: boolean]
  'forward': [req: VirtualRequest]
  'drop': []
}>()

const tabs = [
  { key: 'history', label: 'Histórico', icon: 'i-lucide-history' },
  { key: 'repeater', label: 'Repeater', icon: 'i-lucide-repeat' },
  { key: 'decoder', label: 'Decoder', icon: 'i-lucide-binary' },
  { key: 'comparer', label: 'Comparer', icon: 'i-lucide-git-compare' },
  { key: 'intercept', label: 'Intercept', icon: 'i-lucide-pause' }
]

const active = ref('history')
</script>

<template>
  <div class="flex flex-col gap-4">
    <EfTabs
      v-model="active"
      :items="tabs"
    />
    <ProxyHistory
      v-if="active === 'history'"
      :history="history"
      @replay="emit('replay', $event)"
    />
    <ProxyRepeater
      v-else-if="active === 'repeater'"
      :history="history"
      :send="send"
      :host="host"
    />
    <ProxyDecoder v-else-if="active === 'decoder'" />
    <ProxyComparer
      v-else-if="active === 'comparer'"
      :history="history"
    />
    <ProxyIntercept
      v-else-if="active === 'intercept'"
      :enabled="interceptEnabled"
      :pending="pending"
      @toggle="emit('toggle-intercept', $event)"
      @forward="emit('forward', $event)"
      @drop="emit('drop')"
    />
  </div>
</template>
