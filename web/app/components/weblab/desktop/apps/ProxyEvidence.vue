<script setup lang="ts">
// Painel de Evidências do Borp: lista as requisicoes marcadas com "Manter como
// evidência" na aba HTTP history. Clicar numa evidência mostra a request e a
// response cruas; o botao de lixeira remove da lista. So leitura.
import { computed, ref } from 'vue'
import { formatRawRequest, formatRawResponse } from '~/lib/weblab/proxyKit'
import type { TranscriptEntry } from '~/lib/weblab/types'

const props = defineProps<{
  evidence: TranscriptEntry[]
  host: string
  remove: (id: string) => void
}>()

const selectedId = ref('')

const selected = computed<TranscriptEntry | null>(() =>
  props.evidence.find(entry => entry.id === selectedId.value) ?? null
)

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
  <div class="ef-evidence">
    <p
      v-if="evidence.length === 0"
      class="ef-evidence__empty"
    >
      Nenhuma evidência ainda. Na aba HTTP history, selecione uma requisição e
      clique em "Manter como evidência".
    </p>

    <template v-else>
      <ul class="ef-evidence__list">
        <li
          v-for="entry in evidence"
          :key="entry.id"
          class="ef-evidence__item"
          :class="{ 'ef-evidence__item--on': entry.id === selectedId }"
        >
          <button
            type="button"
            class="ef-evidence__pick"
            @click="selectedId = entry.id"
          >
            <span
              class="ef-evidence__status"
              :class="statusTone(entry.status)"
            >{{ entry.status }}</span>
            <span class="ef-evidence__method">{{ entry.method }}</span>
            <span class="ef-evidence__path">{{ entry.path }}</span>
            <span class="ef-evidence__src">{{ sourceOf(entry) }}</span>
          </button>
          <button
            type="button"
            class="ef-evidence__remove"
            title="Remover evidência"
            @click="remove(entry.id)"
          >
            <UIcon
              name="i-lucide-trash-2"
              class="w-3.5 h-3.5"
            />
          </button>
        </li>
      </ul>

      <div
        v-if="selected"
        class="ef-evidence__panels"
      >
        <div class="ef-evidence__panel">
          <span class="ef-evidence__panel-title">Requisição</span>
          <pre class="ef-evidence__raw">{{ rawRequest }}</pre>
        </div>
        <div class="ef-evidence__panel">
          <span class="ef-evidence__panel-title">Resposta</span>
          <pre class="ef-evidence__raw">{{ rawResponse }}</pre>
        </div>
      </div>
    </template>
  </div>
</template>

<style scoped>
.ef-evidence {
  display: flex;
  flex-direction: column;
  gap: 10px;
  font-size: 12px;
  color: #d4dbe3;
}

.ef-evidence__empty {
  padding: 18px;
  font-size: 12px;
  line-height: 1.5;
  color: #8a94a1;
  text-align: center;
}

.ef-evidence__list {
  display: flex;
  flex-direction: column;
  gap: 3px;
  margin: 0;
  padding: 0;
  list-style: none;
  max-height: 12rem;
  overflow: auto;
}

.ef-evidence__item {
  display: flex;
  align-items: stretch;
  gap: 4px;
  border: 1px solid #3a414b;
  border-radius: 4px;
  background: #1a1f26;
}

.ef-evidence__item--on {
  border-color: #1f4fd0;
}

.ef-evidence__pick {
  display: flex;
  flex: 1;
  align-items: center;
  gap: 8px;
  padding: 5px 8px;
  font-family: "Courier New", monospace;
  font-size: 11px;
  color: #d4dbe3;
  background: none;
  border: none;
  cursor: pointer;
  text-align: left;
}

.ef-evidence__status {
  width: 2.6rem;
  font-weight: 700;
}

.ef-evidence__method {
  width: 3.4rem;
  font-weight: 700;
  color: #cfe9dc;
}

.ef-evidence__path {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: #d9f5e8;
}

.ef-evidence__src {
  color: #9fb6e8;
}

.ef-evidence__remove {
  display: inline-flex;
  align-items: center;
  padding: 0 9px;
  color: #e9b4b0;
  background: none;
  border: none;
  border-left: 1px solid #3a414b;
  cursor: pointer;
}

.ef-evidence__remove:hover {
  color: #ffd4d4;
}

.ef-evidence__panels {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}

.ef-evidence__panel {
  display: flex;
  flex-direction: column;
  gap: 4px;
  min-width: 0;
}

.ef-evidence__panel-title {
  font-size: 11px;
  font-weight: 600;
  color: #9aa4b1;
}

.ef-evidence__raw {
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
  .ef-evidence__panels {
    grid-template-columns: 1fr;
  }
}
</style>
