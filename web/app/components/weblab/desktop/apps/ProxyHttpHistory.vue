<script setup lang="ts">
// Aba HTTP history do Borp: tabela cronologica de tudo que passou pelo proxy,
// com filtro, selecao e acoes (To Repeater/Intruder/Comparer e Keep as
// evidence). Clicar numa linha mostra a request e a response cruas nos paineis
// de baixo. So leitura do historico - nenhuma requisicao e enviada daqui.
import { computed, ref } from 'vue'
import { formatRawRequest, formatRawResponse } from '~/lib/weblab/proxyKit'
import type { TranscriptEntry } from '~/lib/weblab/types'

const props = defineProps<{
  history: TranscriptEntry[]
  host: string
}>()

const emit = defineEmits<{
  clear: []
  toRepeater: [entry: TranscriptEntry]
  toIntruder: [entry: TranscriptEntry]
  toComparer: [entry: TranscriptEntry]
  keepEvidence: [entry: TranscriptEntry]
}>()

const filter = ref('')
const selectedId = ref('')

const rows = computed<TranscriptEntry[]>(() => {
  const query = filter.value.trim().toLowerCase()
  if (!query) return props.history
  return props.history.filter(entry =>
    entry.path.toLowerCase().includes(query)
    || entry.method.toLowerCase().includes(query)
    || String(entry.status).includes(query)
  )
})

const selected = computed<TranscriptEntry | null>(() =>
  props.history.find(entry => entry.id === selectedId.value) ?? null
)

function seqOf(entry: TranscriptEntry): string {
  return entry.id.replace('req-', '')
}

function sourceOf(entry: TranscriptEntry): string {
  return entry.source ?? 'Browser'
}

function statusTone(status: number): string {
  if (status >= 500) return 'text-red-300'
  if (status >= 400) return 'text-amber-300'
  if (status >= 300) return 'text-sky-300'
  return 'text-emerald-300'
}

const rawRequest = computed(() => {
  const entry = selected.value
  if (!entry) return ''
  return formatRawRequest(entry.method, entry.path, props.host, entry.request_body)
})

const rawResponse = computed(() => {
  const entry = selected.value
  if (!entry) return ''
  return formatRawResponse(entry.status, entry.response_headers, entry.response_body)
})
</script>

<template>
  <div class="ef-httphist">
    <div class="ef-httphist__bar">
      <input
        v-model="filter"
        type="text"
        spellcheck="false"
        class="ef-httphist__filter"
        placeholder="Filtrar por caminho, método ou status"
      >
      <button
        type="button"
        class="ef-httphist__clear"
        :disabled="history.length === 0"
        @click="emit('clear')"
      >
        <UIcon
          name="i-lucide-trash-2"
          class="w-3.5 h-3.5"
        />
        Limpar
      </button>
    </div>

    <div class="ef-httphist__table-wrap">
      <table class="ef-httphist__table">
        <thead>
          <tr>
            <th class="ef-httphist__num">
              #
            </th>
            <th>Host</th>
            <th class="ef-httphist__method">
              Método
            </th>
            <th>Caminho</th>
            <th class="ef-httphist__status">
              Status
            </th>
            <th class="ef-httphist__len">
              Tamanho
            </th>
            <th class="ef-httphist__src">
              Origem
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="entry in rows"
            :key="entry.id"
            class="ef-httphist__row"
            :class="{ 'ef-httphist__row--on': entry.id === selectedId }"
            @click="selectedId = entry.id"
          >
            <td class="ef-httphist__num">
              {{ seqOf(entry) }}
            </td>
            <td class="ef-httphist__hostcell">
              {{ host || 'lab.local' }}
            </td>
            <td class="ef-httphist__method">
              {{ entry.method }}
            </td>
            <td class="ef-httphist__pathcell">
              {{ entry.path }}
            </td>
            <td
              class="ef-httphist__status"
              :class="statusTone(entry.status)"
            >
              {{ entry.status }}
            </td>
            <td class="ef-httphist__len">
              {{ entry.response_body.length }}
            </td>
            <td class="ef-httphist__src">
              {{ sourceOf(entry) }}
            </td>
          </tr>
        </tbody>
      </table>
      <p
        v-if="rows.length === 0"
        class="ef-httphist__empty"
      >
        {{ history.length === 0
          ? 'Nenhuma requisição ainda. Navegue pelo site para preencher o histórico.'
          : 'Nenhuma requisição casa com o filtro.' }}
      </p>
    </div>

    <div
      v-if="selected"
      class="ef-httphist__actions"
    >
      <button
        type="button"
        class="ef-httphist__action"
        @click="emit('toRepeater', selected)"
      >
        <UIcon
          name="i-lucide-repeat"
          class="w-3.5 h-3.5"
        />
        To Repeater
      </button>
      <button
        type="button"
        class="ef-httphist__action"
        @click="emit('toIntruder', selected)"
      >
        <UIcon
          name="i-lucide-crosshair"
          class="w-3.5 h-3.5"
        />
        To Intruder
      </button>
      <button
        type="button"
        class="ef-httphist__action"
        @click="emit('toComparer', selected)"
      >
        <UIcon
          name="i-lucide-git-compare"
          class="w-3.5 h-3.5"
        />
        To Comparer
      </button>
      <button
        type="button"
        class="ef-httphist__action ef-httphist__action--evidence"
        @click="emit('keepEvidence', selected)"
      >
        <UIcon
          name="i-lucide-flag"
          class="w-3.5 h-3.5"
        />
        Manter como evidência
      </button>
    </div>

    <div
      v-if="selected"
      class="ef-httphist__panels"
    >
      <div class="ef-httphist__panel">
        <span class="ef-httphist__panel-title">Requisição</span>
        <pre class="ef-httphist__raw">{{ rawRequest }}</pre>
      </div>
      <div class="ef-httphist__panel">
        <span class="ef-httphist__panel-title">Resposta</span>
        <pre class="ef-httphist__raw">{{ rawResponse }}</pre>
      </div>
    </div>
  </div>
</template>

<style scoped>
.ef-httphist {
  display: flex;
  flex-direction: column;
  gap: 8px;
  font-size: 12px;
  color: #d4dbe3;
}

.ef-httphist__bar {
  display: flex;
  gap: 8px;
}

.ef-httphist__filter {
  flex: 1;
  padding: 5px 9px;
  font-size: 12px;
  color: #e6ebf1;
  background: #1a1f26;
  border: 1px solid #3a414b;
  border-radius: 4px;
}

.ef-httphist__filter:focus {
  outline: none;
  border-color: #1f4fd0;
}

.ef-httphist__clear {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 5px 10px;
  font-size: 11px;
  font-weight: 600;
  color: #e9b4b0;
  background: #2b313a;
  border: 1px solid #3a414b;
  border-radius: 4px;
  cursor: pointer;
}

.ef-httphist__clear:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.ef-httphist__table-wrap {
  max-height: 14rem;
  overflow: auto;
  border: 1px solid #3a414b;
  border-radius: 4px;
}

.ef-httphist__table {
  width: 100%;
  border-collapse: collapse;
  font-family: "Courier New", monospace;
  font-size: 11px;
}

.ef-httphist__table thead th {
  position: sticky;
  top: 0;
  z-index: 1;
  padding: 5px 8px;
  text-align: left;
  font-weight: 700;
  color: #9aa4b1;
  background: #20262e;
  border-bottom: 1px solid #3a414b;
}

.ef-httphist__row {
  cursor: pointer;
}

.ef-httphist__row:hover {
  background: #262d36;
}

.ef-httphist__row--on {
  background: #1f3a6b;
}

.ef-httphist__row td {
  padding: 4px 8px;
  border-bottom: 1px solid #2b313a;
  white-space: nowrap;
}

.ef-httphist__num {
  width: 2.4rem;
  color: #8a94a1;
}

.ef-httphist__method {
  width: 4rem;
  font-weight: 700;
  color: #cfe9dc;
}

.ef-httphist__status {
  width: 3.4rem;
  font-weight: 700;
}

.ef-httphist__len {
  width: 4rem;
  color: #8a94a1;
}

.ef-httphist__src {
  width: 5rem;
  color: #9fb6e8;
}

.ef-httphist__hostcell {
  color: #8a94a1;
}

.ef-httphist__pathcell {
  max-width: 0;
  width: 100%;
  overflow: hidden;
  text-overflow: ellipsis;
  color: #d9f5e8;
}

.ef-httphist__empty {
  padding: 14px;
  font-family: "Segoe UI", system-ui, sans-serif;
  font-size: 12px;
  color: #8a94a1;
  text-align: center;
}

.ef-httphist__actions {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

.ef-httphist__action {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 9px;
  font-size: 11px;
  font-weight: 600;
  color: #d4dbe3;
  background: #2b313a;
  border: 1px solid #3a414b;
  border-radius: 4px;
  cursor: pointer;
}

.ef-httphist__action:hover {
  color: #fff;
  background: #343b45;
}

.ef-httphist__action--evidence {
  color: #f3d79a;
  border-color: #6b5a2a;
}

.ef-httphist__panels {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}

.ef-httphist__panel {
  display: flex;
  flex-direction: column;
  gap: 4px;
  min-width: 0;
}

.ef-httphist__panel-title {
  font-size: 11px;
  font-weight: 600;
  color: #9aa4b1;
}

.ef-httphist__raw {
  max-height: 12rem;
  overflow: auto;
  margin: 0;
  padding: 8px;
  font-family: "Courier New", monospace;
  font-size: 11px;
  line-height: 1.5;
  color: #cfe9dc;
  white-space: pre-wrap;
  word-break: break-word;
  background: #11161c;
  border: 1px solid #3a414b;
  border-radius: 4px;
}

@media (max-width: 640px) {
  .ef-httphist__panels {
    grid-template-columns: 1fr;
  }
}
</style>
