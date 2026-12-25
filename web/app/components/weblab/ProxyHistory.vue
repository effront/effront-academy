<script setup lang="ts">
// Aba Historico do proxy: lista cada requisicao/resposta que passou pelo motor,
// com status (EfStatusPill) e replay. Lista simples e rolavel no B1; a
// virtualizacao (@tanstack/vue-virtual) entra no B2 quando o historico crescer.
import type { TranscriptEntry } from '~/lib/weblab/types'

defineProps<{ history: TranscriptEntry[] }>()

const emit = defineEmits<{ replay: [entry: TranscriptEntry] }>()

function statusTone(status: number): 'success' | 'pending' | 'danger' | 'neutral' {
  if (status >= 400) return 'danger'
  if (status >= 300) return 'pending'
  if (status >= 200) return 'success'
  return 'neutral'
}
</script>

<template>
  <EfEmptyState
    v-if="history.length === 0"
    icon="i-lucide-history"
    title="Nenhuma requisição ainda"
    description="Navegue pelo site virtual para registrar as requisições aqui. Cada passo fica disponível para replay."
  />
  <div
    v-else
    class="max-h-[26rem] overflow-y-auto pr-1 space-y-1.5"
  >
    <div
      v-for="entry in history"
      :key="entry.id"
      class="flex items-center gap-3 rounded-lg border border-ef-primary bg-ef-container-inset px-3 py-2"
    >
      <EfStatusPill
        :tone="statusTone(entry.status)"
        :label="String(entry.status)"
      />
      <span class="text-[10px] font-mono font-semibold text-ef-subdued uppercase w-12 shrink-0">
        {{ entry.method }}
      </span>
      <span class="text-xs font-mono text-ef-secondary truncate flex-1">
        {{ entry.path }}
      </span>
      <button
        type="button"
        class="shrink-0 p-1.5 rounded hover:bg-ef-container-hover transition-colors"
        title="Reenviar"
        @click="emit('replay', entry)"
      >
        <UIcon
          name="i-lucide-repeat"
          class="w-3.5 h-3.5 text-ef-hint"
        />
      </button>
    </div>
  </div>
</template>
