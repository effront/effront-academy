<script setup lang="ts">
// Orquestrador do WebLab: layout de duas colunas (navegador virtual + console
// do proxy) dentro de EfCard. Deve ser montado sempre dentro de <ClientOnly>
// (depende de iframe/postMessage/crypto).
import type { TranscriptEntry } from '~/lib/weblab/types'

const props = defineProps<{ slug: string }>()

const {
  history,
  currentResponse,
  currentPath,
  loading,
  error,
  hostname,
  title,
  init,
  navigate,
  replay,
  reset
} = useWebLab(props.slug)

function onNavigate(payload: { method: string, path: string, body?: Record<string, string> }) {
  navigate(payload.method, payload.path, payload.body)
}

function onReplay(entry: TranscriptEntry) {
  replay(entry)
}

onMounted(() => {
  void init()
})
</script>

<template>
  <EfCard pad="lg">
    <div class="flex items-center justify-between gap-3 mb-4">
      <div class="flex items-center gap-2">
        <UIcon
          name="i-lucide-globe"
          class="w-4 h-4 text-emerald-400"
        />
        <h2 class="text-sm font-bold text-ef-primary">
          {{ title || 'WebLab' }}
        </h2>
      </div>
      <button
        type="button"
        class="inline-flex items-center gap-1.5 text-xs text-ef-subdued hover:text-ef-secondary transition-colors"
        title="Reiniciar o laboratório"
        @click="reset"
      >
        <UIcon
          name="i-lucide-rotate-ccw"
          class="w-3.5 h-3.5"
        />
        Reiniciar
      </button>
    </div>

    <div
      v-if="error"
      class="rounded-lg border border-red-500/20 bg-red-500/10 p-4 text-sm text-red-300"
    >
      {{ error }}
    </div>

    <div
      v-else-if="loading"
      class="rounded-lg border border-ef-primary bg-ef-container-inset p-8 text-center text-sm text-ef-subdued"
    >
      Carregando o ambiente...
    </div>

    <div
      v-else
      class="grid grid-cols-1 lg:grid-cols-2 gap-5"
    >
      <VirtualBrowser
        :response="currentResponse"
        :hostname="hostname"
        :path="currentPath"
        @navigate="onNavigate"
      />
      <ProxyConsole
        :history="history"
        @replay="onReplay"
      />
    </div>
  </EfCard>
</template>
