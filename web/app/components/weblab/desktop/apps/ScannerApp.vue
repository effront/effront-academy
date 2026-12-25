<script setup lang="ts">
// Scanner de portas do desktop, no estilo do OhmZ da Effront. A UX e a cara sao
// da ferramenta real, mas aqui NAO roda o binario Zig nem toca a rede: o motor
// do WebLab e HTTP em memoria, sem portas. Isto le os servicos declarados no
// fixture (ou um padrao do host) e renderiza um scan. A logica pura vem de
// lib/weblab/scanner (varrida pelo guard noExec).
import { computed, onBeforeUnmount, ref } from 'vue'
import { resolveServices } from '~/lib/weblab/scanner'
import type { ScanRow } from '~/lib/weblab/scanner'
import type { WebLabService } from '~/lib/weblab/types'

const props = defineProps<{
  host: string
  services?: WebLabService[]
}>()

const emit = defineEmits<{
  (event: 'open', payload: { method: string, path: string }): void
}>()

const target = computed(() => props.host || 'lab.local')
const all = computed<ScanRow[]>(() => resolveServices(props.host, props.services))

const revealed = ref<ScanRow[]>([])
const scanning = ref(false)
const done = ref(0)
let timer: ReturnType<typeof setTimeout> | null = null

const openCount = computed(() => revealed.value.filter(r => r.state === 'open').length)

const STATE_LABEL = new Map<ScanRow['state'], string>([
  ['open', 'OPEN'],
  ['filtered', 'FILTRADA'],
  ['closed', 'FECHADA']
])

function stateLabel(state: ScanRow['state']): string {
  return STATE_LABEL.get(state) ?? '-'
}

function isWeb(row: ScanRow): boolean {
  return row.state === 'open' && (row.service === 'http' || row.service === 'https')
}

function step(rows: ScanRow[], index: number): void {
  if (index >= rows.length) {
    scanning.value = false
    timer = null
    return
  }
  const row = rows[index]
  if (row) revealed.value = [...revealed.value, row]
  done.value = index + 1
  timer = setTimeout(() => {
    step(rows, index + 1)
  }, 140)
}

function scan(): void {
  if (scanning.value) return
  const rows = all.value
  revealed.value = []
  done.value = 0
  if (!rows.length) return
  scanning.value = true
  step(rows, 0)
}

onBeforeUnmount(() => {
  if (timer) clearTimeout(timer)
})
</script>

<template>
  <div class="ef-scan">
    <div class="ef-scan__target">
      <UIcon
        name="i-lucide-radar"
        class="w-3.5 h-3.5 text-emerald-400/80"
      />
      <span>Alvo:</span>
      <span class="ef-scan__host">{{ target }}</span>
      <button
        type="button"
        class="ef-scan__go"
        :disabled="scanning"
        @click="scan"
      >
        {{ scanning ? 'Escaneando...' : 'Escanear' }}
      </button>
    </div>

    <div class="ef-scan__bar">
      <span>{{ done }}/{{ all.length }} portas - {{ openCount }} aberta(s)</span>
    </div>

    <ul
      v-if="revealed.length"
      class="ef-scan__list"
    >
      <li
        v-for="row in revealed"
        :key="`${row.proto}-${row.port}`"
        class="ef-scan__item"
        :class="`ef-scan__item--${row.state}`"
      >
        <span class="ef-scan__port">{{ row.port }}/{{ row.proto }}</span>
        <span class="ef-scan__state">{{ stateLabel(row.state) }}</span>
        <span class="ef-scan__svc">{{ row.service }}</span>
        <span class="ef-scan__banner">{{ row.banner }}</span>
        <button
          v-if="isWeb(row)"
          type="button"
          class="ef-scan__open"
          title="Abrir no navegador"
          @click="emit('open', { method: 'GET', path: '/' })"
        >
          abrir
        </button>
      </li>
    </ul>
    <p
      v-else
      class="ef-scan__empty"
    >
      Clique em Escanear para mapear as portas e serviços do alvo. Portas web abertas podem ser abertas no navegador.
    </p>
  </div>
</template>

<style scoped>
.ef-scan {
  display: flex;
  flex-direction: column;
  gap: 10px;
  font-family: "Courier New", monospace;
  color: #d4ece0;
}

.ef-scan__target {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 11px;
  color: #7f9a8e;
}

.ef-scan__host {
  color: #cfe9dc;
}

.ef-scan__go {
  margin-left: auto;
  padding: 5px 12px;
  font-size: 12px;
  font-weight: 700;
  color: #052b18;
  background: #22c55e;
  border: none;
  border-radius: 4px;
  cursor: pointer;
}

.ef-scan__go:hover:not(:disabled) {
  background: #34d873;
}

.ef-scan__go:disabled {
  opacity: 0.6;
  cursor: default;
}

.ef-scan__bar {
  font-size: 11px;
  color: #7f9a8e;
}

.ef-scan__list {
  display: flex;
  flex-direction: column;
  gap: 3px;
  margin: 0;
  padding: 0;
  list-style: none;
  max-height: 16rem;
  overflow: auto;
}

.ef-scan__item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 4px 8px;
  font-size: 12px;
  background: #0d1f17;
  border-left: 3px solid #2b6b49;
}

.ef-scan__item--filtered {
  border-left-color: #d7a32a;
  opacity: 0.85;
}

.ef-scan__item--closed {
  border-left-color: #3a4642;
  opacity: 0.55;
}

.ef-scan__port {
  width: 5.2rem;
  font-weight: 700;
  color: #e9fff4;
}

.ef-scan__state {
  width: 4.6rem;
  font-size: 10px;
  letter-spacing: 0.06em;
  color: #8be6b6;
}

.ef-scan__svc {
  width: 5rem;
  color: #9fe8c6;
}

.ef-scan__banner {
  flex: 1;
  color: #7f9a8e;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.ef-scan__open {
  color: #9fe8c6;
  background: none;
  border: none;
  cursor: pointer;
  font-family: inherit;
  font-size: 11px;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.ef-scan__open:hover {
  color: #d9f5e8;
}

.ef-scan__empty {
  font-size: 12px;
  color: #7f9a8e;
  line-height: 1.5;
}
</style>
