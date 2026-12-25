<script setup lang="ts">
// Intruder do desktop retro: pega uma requisicao base com um marcador, troca o
// marcador por cada payload de uma lista e dispara tudo pelo mesmo
// VirtualServer (funcao send injetada). A logica de montagem/comparacao e pura
// (lib/weblab/intruder); aqui so cuidamos do formulario e da tabela.
import { computed, ref, watch } from 'vue'
import { runIntruder, INTRUDER_MAX_PAYLOADS, type IntruderResult } from '~/lib/weblab/intruder'
import { formatBody } from '~/lib/weblab/proxyKit'
import type { TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  send: (req: VirtualRequest) => VirtualResponse | null
  // Requisicao enviada pela aba HTTP history ("To Intruder"). Carrega a base.
  seed?: TranscriptEntry | null
}>()

const method = ref('GET')
const path = ref('/orders/§')
const marker = ref('§')
const bodyText = ref('')
const payloadsText = ref('1001\n1002\n2001\n9999')
const results = ref<IntruderResult[]>([])
const ran = ref(false)

// Converte o corpo "chave=valor" (uma por linha) num Record simples, sem acesso
// por colchete (Object.fromEntries para nao disparar o Codacy).
function parseBody(text: string): Record<string, string> | undefined {
  const pairs = text
    .split('\n')
    .map(line => line.trim())
    .filter(Boolean)
    .map<[string, string]>((line) => {
      const eq = line.indexOf('=')
      if (eq === -1) return [line, '']
      return [line.slice(0, eq).trim(), line.slice(eq + 1)]
    })
  if (!pairs.length) return undefined
  return Object.fromEntries(pairs)
}

function parsePayloads(text: string): string[] {
  return text.split('\n').map(line => line.trim()).filter(Boolean)
}

function run(): void {
  const payloads = parsePayloads(payloadsText.value)
  results.value = runIntruder(
    {
      method: method.value,
      path: path.value,
      body: method.value === 'GET' ? undefined : parseBody(bodyText.value),
      marker: marker.value,
      payloads
    },
    props.send
  )
  ran.value = true
}

const hits = computed(() => results.value.filter(row => row.match).length)
const payloadCount = computed(() => parsePayloads(payloadsText.value).length)
const truncated = computed(() => payloadCount.value > INTRUDER_MAX_PAYLOADS)

// Semente vinda do HTTP history: carrega metodo/caminho/corpo como base, sem
// mexer no marcador nem na lista de payloads.
watch(() => props.seed, (entry) => {
  if (!entry) return
  method.value = entry.method === 'GET' ? 'GET' : 'POST'
  path.value = entry.path
  bodyText.value = formatBody(entry.request_body)
  results.value = []
  ran.value = false
})
</script>

<template>
  <div class="flex flex-col gap-3 text-xs">
    <p class="text-ef-subdued leading-relaxed">
      Troque o marcador <code class="text-emerald-300">{{ marker || '§' }}</code> na
      requisição por cada payload e dispare o lote. As respostas que destoam da
      maioria (status ou tamanho) ficam marcadas - é onde costuma estar o acerto.
    </p>

    <div class="flex flex-wrap gap-2">
      <label class="flex flex-col gap-1">
        <span class="text-ef-subdued">Método</span>
        <select
          v-model="method"
          class="rounded-md border border-ef-primary bg-ef-container-inset px-2 py-1 text-ef-secondary focus:outline-none focus:border-emerald-500/40"
        >
          <option value="GET">GET</option>
          <option value="POST">POST</option>
        </select>
      </label>
      <label class="flex flex-col gap-1">
        <span class="text-ef-subdued">Marcador</span>
        <input
          v-model="marker"
          class="w-16 rounded-md border border-ef-primary bg-ef-container-inset px-2 py-1 text-ef-secondary focus:outline-none focus:border-emerald-500/40"
        >
      </label>
      <label class="flex flex-1 flex-col gap-1 min-w-40">
        <span class="text-ef-subdued">Caminho</span>
        <input
          v-model="path"
          spellcheck="false"
          class="w-full rounded-md border border-ef-primary bg-ef-container-inset px-2 py-1 font-mono text-ef-secondary focus:outline-none focus:border-emerald-500/40"
        >
      </label>
    </div>

    <label
      v-if="method !== 'GET'"
      class="flex flex-col gap-1"
    >
      <span class="text-ef-subdued">Corpo (uma chave=valor por linha)</span>
      <textarea
        v-model="bodyText"
        rows="2"
        spellcheck="false"
        class="w-full rounded-md border border-ef-primary bg-ef-container-inset p-2 font-mono text-ef-secondary resize-y focus:outline-none focus:border-emerald-500/40"
        placeholder="email=§&#10;password=senha"
      />
    </label>

    <label class="flex flex-col gap-1">
      <span class="text-ef-subdued">Payloads (um por linha)</span>
      <textarea
        v-model="payloadsText"
        rows="4"
        spellcheck="false"
        class="w-full rounded-md border border-ef-primary bg-ef-container-inset p-2 font-mono text-ef-secondary resize-y focus:outline-none focus:border-emerald-500/40"
      />
    </label>

    <div>
      <button
        type="button"
        class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-emerald-500/90 font-semibold text-emerald-950 hover:bg-emerald-400 transition-colors"
        @click="run"
      >
        <UIcon
          name="i-lucide-play"
          class="w-3.5 h-3.5"
        />
        Disparar ({{ payloadCount }})
      </button>
      <p
        v-if="truncated"
        class="mt-1.5 text-amber-300"
      >
        Máximo de {{ INTRUDER_MAX_PAYLOADS }} payloads por disparo - o restante é ignorado.
      </p>
    </div>

    <div
      v-if="ran"
      class="flex flex-col gap-1.5"
    >
      <p class="text-ef-subdued">
        {{ results.length }} requisições, {{ hits }} anomalia(s)
      </p>
      <table class="w-full border-collapse text-left font-mono">
        <thead>
          <tr class="text-ef-subdued">
            <th class="border-b border-ef-primary py-1 pr-2 font-medium">
              Payload
            </th>
            <th class="border-b border-ef-primary py-1 pr-2 font-medium">
              Status
            </th>
            <th class="border-b border-ef-primary py-1 pr-2 font-medium">
              Tamanho
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="(row, index) in results"
            :key="index"
            :class="row.match ? 'text-emerald-300' : 'text-ef-secondary'"
          >
            <td class="border-b border-ef-primary/40 py-1 pr-2 break-all">
              {{ row.payload }}
            </td>
            <td class="border-b border-ef-primary/40 py-1 pr-2">
              {{ row.status }}
            </td>
            <td class="border-b border-ef-primary/40 py-1 pr-2">
              {{ row.length }}
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
