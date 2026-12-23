<script setup lang="ts">
// Navegador virtual: renderiza a resposta do motor num <iframe sandbox srcdoc>.
//
// Seguranca (decisao 8 do plano):
// - sandbox="allow-scripts" SEM allow-same-origin (origem opaca) e SEM
//   allow-forms/popups/top-navigation. O pai nao le location/forms do iframe.
// - O corpo e sanitizado (sanitizeDoc) ANTES de virar srcdoc.
// - Um shim confiavel, escrito por nos (nunca pelo pack), e injetado depois da
//   sanitizacao e autorizado por um nonce na CSP do srcdoc. Ele intercepta
//   cliques em <a> e submits de <form> e manda postMessage ao pai.
// - O pai valida event.source === iframe.contentWindow, o type na allowlist e o
//   nonce; nunca executa nada vindo do payload.
import { buildIframeDoc } from '~/lib/weblab/renderDoc'
import type { VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  response: VirtualResponse | null
  hostname: string
  path: string
  // Esconde o chip "Endereço" quando quem embute ja tem barra propria (ex.: o
  // BrowserApp do desktop, que desenha a moldura de navegador).
  hideAddress?: boolean
  // Faz o iframe preencher a altura disponivel em vez da altura fixa.
  fill?: boolean
}>()

const emit = defineEmits<{
  navigate: [payload: { method: string, path: string, body?: Record<string, string> }]
}>()

const iframeRef = ref<HTMLIFrameElement | null>(null)
const nonce = ref('')
const srcdoc = ref('')

function genNonce(): string {
  const bytes = new Uint8Array(16)
  crypto.getRandomValues(bytes)
  return Array.from(bytes, b => b.toString(16).padStart(2, '0')).join('')
}

watch(() => props.response, (res) => {
  nonce.value = genNonce()
  srcdoc.value = buildIframeDoc(res?.body ?? '', nonce.value)
}, { immediate: true })

const fullUrl = computed(() => `https://${props.hostname}${props.path}`)

function onMessage(event: MessageEvent) {
  const iframe = iframeRef.value
  if (!iframe || event.source !== iframe.contentWindow) return
  const data = event.data as { type?: string, nonce?: string, method?: string, path?: string, body?: Record<string, string> }
  if (data?.type !== 'weblab:navigate') return
  if (data.nonce !== nonce.value) return
  if (typeof data.path !== 'string') return
  emit('navigate', {
    method: (data.method ?? 'GET').toUpperCase(),
    path: data.path,
    body: data.body
  })
}

onMounted(() => window.addEventListener('message', onMessage))
onBeforeUnmount(() => window.removeEventListener('message', onMessage))
</script>

<template>
  <div
    class="flex flex-col gap-3"
    :class="{ 'h-full min-h-0 gap-0': fill }"
  >
    <EfEntryPoint
      v-if="!hideAddress"
      label="Endereço"
      :copy-value="fullUrl"
    >
      {{ fullUrl }}
    </EfEntryPoint>
    <div
      class="bg-white overflow-hidden"
      :class="fill ? 'flex-1 min-h-0' : 'rounded-lg border border-ef-primary'"
    >
      <iframe
        ref="iframeRef"
        title="Navegador virtual do WebLab"
        sandbox="allow-scripts"
        :srcdoc="srcdoc"
        class="w-full bg-[#0a0a0a]"
        :class="fill ? 'h-full' : 'h-[28rem]'"
      />
    </div>
  </div>
</template>
