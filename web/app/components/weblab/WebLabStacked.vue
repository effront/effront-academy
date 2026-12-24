<script setup lang="ts">
// Apresentacao empilhada do WebLab (fallback para telas estreitas/toque): uma
// coluna com navegador virtual + console do proxy (com Intercept) dentro de
// EfCard. Sem janelas arrastaveis - legivel no mobile, sem overflow horizontal.
// Era o corpo do WebLabRunner original; o motor/seguranca seguem intactos.
import type { TranscriptEntry, VirtualRequest } from '~/lib/weblab/types'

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
  send,
  replay,
  reset
} = useWebLab(props.slug)

// Interceptacao: quando ligada, a navegacao do navegador virtual para aqui
// (pending) antes de ir ao motor, para edicao. Reusa o bridge postMessage ja
// existente; o runner apenas adia a chamada a navigate.
const interceptEnabled = ref(false)
const pending = ref<VirtualRequest | null>(null)

function onNavigate(payload: { method: string, path: string, body?: Record<string, string> }) {
  if (interceptEnabled.value) {
    pending.value = { method: payload.method, path: payload.path, body: payload.body }
    return
  }
  navigate(payload.method, payload.path, payload.body)
}

function onReplay(entry: TranscriptEntry) {
  replay(entry)
}

function onToggleIntercept(value: boolean) {
  interceptEnabled.value = value
  if (!value) pending.value = null
}

function onForward(req: VirtualRequest) {
  navigate(req.method, req.path, req.body)
  pending.value = null
}

function onDrop() {
  pending.value = null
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
      class="grid grid-cols-1 gap-5"
    >
      <div class="min-w-0">
        <VirtualBrowser
          :response="currentResponse"
          :hostname="hostname"
          :path="currentPath"
          @navigate="onNavigate"
        />
      </div>
      <div class="min-w-0">
        <ProxyConsole
          :history="history"
          :send="send"
          :host="hostname"
          :intercept-enabled="interceptEnabled"
          :pending="pending"
          @replay="onReplay"
          @toggle-intercept="onToggleIntercept"
          @forward="onForward"
          @drop="onDrop"
        />
      </div>
    </div>
  </EfCard>
</template>
