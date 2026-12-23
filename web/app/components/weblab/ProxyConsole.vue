<script setup lang="ts">
// Console do proxy didatico. No B1 so a aba Historico tem conteudo; as outras
// keys (Repeater/Decoder/Comparer/Intercept) ja ficam declaradas para o B2,
// com um estado honesto indicando quando chegam.
import type { TranscriptEntry } from '~/lib/weblab/types'

defineProps<{ history: TranscriptEntry[] }>()

const emit = defineEmits<{ replay: [entry: TranscriptEntry] }>()

const tabs = [
  { key: 'history', label: 'Histórico', icon: 'i-lucide-history' },
  { key: 'repeater', label: 'Repeater', icon: 'i-lucide-repeat' },
  { key: 'decoder', label: 'Decoder', icon: 'i-lucide-binary' },
  { key: 'comparer', label: 'Comparer', icon: 'i-lucide-git-compare' },
  { key: 'intercept', label: 'Intercept', icon: 'i-lucide-pause' }
]

const active = ref('history')

function onReplay(entry: TranscriptEntry) {
  emit('replay', entry)
}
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
      @replay="onReplay"
    />
    <EfEmptyState
      v-else
      icon="i-lucide-construction"
      title="Disponível no B2"
      description="Repeater, Decoder, Comparer e Intercept chegam na próxima fase do WebLab. O histórico já funciona."
    />
  </div>
</template>
