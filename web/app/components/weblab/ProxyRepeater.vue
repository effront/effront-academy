<script setup lang="ts">
// Repeater do proxy didatico: pega uma requisicao do historico, deixa editar
// metodo/path/corpo e reenvia pelo motor (via a funcao send do runner),
// mostrando a resposta crua. O corpo e editado como linhas chave=valor.
import { computed, ref, watch } from 'vue'
import type { TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'
import { draftFromEntry, draftToRequest, formatRawResponse, splitMethodPath } from '~/lib/weblab/proxyKit'

const props = defineProps<{
  history: TranscriptEntry[]
  send: (req: VirtualRequest) => VirtualResponse | null
  host: string
  // Requisicao enviada pela aba HTTP history ("To Repeater"). Carrega no editor.
  seed?: TranscriptEntry | null
}>()

const methods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE']
const method = ref('GET')
const path = ref('/')
const bodyText = ref('')
const response = ref<VirtualResponse | null>(null)

const target = computed(() => props.host || 'lab.local')

// Previa do request em HTTP cru, montada ao vivo a partir dos campos editaveis.
// So exibicao: o envio continua passando method/path/body pelo motor. O corpo
// chave=valor vira form-urlencoded (chave=valor&chave=valor), como num POST real.
const rawRequest = computed(() => {
  const norm = splitMethodPath(method.value, path.value)
  const lines = [`${norm.method} ${norm.path} HTTP/1.1`, `Host: ${target.value}`]
  const rawBody = bodyText.value.split('\n').map(line => line.trim()).filter(Boolean).join('&')
  if (rawBody) {
    lines.push('Content-Type: application/x-www-form-urlencoded')
    return `${lines.join('\n')}\n\n${rawBody}`
  }
  return lines.join('\n')
})

function loadFrom(entry: TranscriptEntry) {
  const draft = draftFromEntry(entry)
  method.value = draft.method
  path.value = draft.path
  bodyText.value = draft.bodyText
  response.value = null
}

const lastEntry = computed(() => props.history[props.history.length - 1] ?? null)

function loadLast() {
  const entry = lastEntry.value
  if (entry) loadFrom(entry)
}

// Uma nova semente vinda do HTTP history carrega direto no editor.
watch(() => props.seed, (entry) => {
  if (entry) loadFrom(entry)
})

function sendRequest() {
  const req = draftToRequest({ method: method.value, path: path.value, bodyText: bodyText.value })
  response.value = props.send(req)
}

const rawResponse = computed(() => {
  const res = response.value
  if (!res) return ''
  return formatRawResponse(res.status, res.headers, res.body)
})
</script>

<template>
  <div class="flex flex-col gap-3">
    <div class="flex items-center justify-between gap-2">
      <span class="text-xs font-medium text-ef-subdued">Requisição</span>
      <button
        type="button"
        :disabled="!lastEntry"
        class="inline-flex items-center gap-1.5 text-xs text-ef-subdued hover:text-ef-secondary transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
        title="Captura a última requisição que você fez no navegador para você adulterar aqui"
        @click="loadLast"
      >
        <UIcon
          name="i-lucide-download"
          class="w-3.5 h-3.5"
        />
        Capturar do navegador
      </button>
    </div>

    <div class="flex items-center gap-1.5 text-xs text-ef-subdued">
      <UIcon
        name="i-lucide-crosshair"
        class="w-3.5 h-3.5 text-emerald-400/80"
      />
      <span>Alvo:</span>
      <span class="font-mono text-ef-secondary">https://{{ target }}</span>
    </div>

    <div class="flex gap-2">
      <select
        v-model="method"
        class="rounded-lg border border-ef-primary bg-ef-container-inset px-2 py-1.5 font-mono text-xs text-ef-secondary focus:outline-none focus:border-emerald-500/40"
      >
        <option
          v-for="m in methods"
          :key="m"
          :value="m"
        >
          {{ m }}
        </option>
      </select>
      <input
        v-model="path"
        type="text"
        spellcheck="false"
        class="flex-1 rounded-lg border border-ef-primary bg-ef-container-inset px-2.5 py-1.5 font-mono text-xs text-ef-secondary focus:outline-none focus:border-emerald-500/40"
        placeholder="/caminho?param=valor"
      >
    </div>

    <label class="flex flex-col gap-1.5">
      <span class="text-xs font-medium text-ef-subdued">Corpo (uma linha chave=valor)</span>
      <textarea
        v-model="bodyText"
        rows="3"
        spellcheck="false"
        class="w-full rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-xs text-ef-secondary resize-y focus:outline-none focus:border-emerald-500/40"
        placeholder="email=ana@loja.test&#10;password=ana123"
      />
    </label>

    <div class="flex flex-col gap-1.5">
      <span class="text-xs font-medium text-ef-subdued">Requisição (HTTP)</span>
      <pre class="max-h-[9rem] overflow-auto rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-[11px] leading-relaxed text-ef-subdued whitespace-pre-wrap break-words">{{ rawRequest }}</pre>
    </div>

    <button
      type="button"
      class="inline-flex w-fit items-center gap-1.5 px-3 py-1.5 rounded-md bg-emerald-500/90 text-xs font-semibold text-emerald-950 hover:bg-emerald-400 transition-colors"
      @click="sendRequest"
    >
      <UIcon
        name="i-lucide-send"
        class="w-3.5 h-3.5"
      />
      Enviar
    </button>

    <div
      v-if="rawResponse"
      class="flex flex-col gap-1.5"
    >
      <span class="text-xs font-medium text-ef-subdued">Resposta</span>
      <pre class="max-h-[16rem] overflow-auto rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-[11px] leading-relaxed text-ef-secondary whitespace-pre-wrap break-words">{{ rawResponse }}</pre>
    </div>
    <EfEmptyState
      v-else
      icon="i-lucide-repeat"
      title="Sem resposta ainda"
      description="Capture uma requisição do navegador ou monte uma manualmente, adultere o que quiser e clique em Enviar."
    />
  </div>
</template>
