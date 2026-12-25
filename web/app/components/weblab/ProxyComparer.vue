<script setup lang="ts">
// Comparer do proxy didatico: escolhe duas requisicoes do historico e mostra um
// diff por linha dos corpos de resposta. Util para comparar, por exemplo, o
// acesso legitimo contra o acesso explorado (IDOR) ou o login normal contra o
// bypass. O diff vem de lib/weblab/diff (puro).
import { computed, ref, watch } from 'vue'
import type { TranscriptEntry } from '~/lib/weblab/types'
import { diffLines, diffSummary } from '~/lib/weblab/diff'

const props = defineProps<{
  history: TranscriptEntry[]
  // Id de uma requisicao enviada pela aba HTTP history ("To Comparer"). Ocupa o
  // primeiro lado livre (A, depois B).
  seedId?: string
}>()

const leftId = ref('')
const rightId = ref('')

watch(() => props.seedId, (id) => {
  if (!id) return
  if (!leftId.value || leftId.value === id) {
    leftId.value = id
    return
  }
  rightId.value = id
})

function entryLabel(entry: TranscriptEntry): string {
  return `#${entry.id.replace('req-', '')} ${entry.method} ${entry.path} (${entry.status})`
}

function bodyOf(id: string): string {
  return props.history.find(entry => entry.id === id)?.response_body ?? ''
}

const canCompare = computed(() => Boolean(leftId.value) && Boolean(rightId.value))

const lines = computed(() => {
  if (!canCompare.value) return []
  return diffLines(bodyOf(leftId.value), bodyOf(rightId.value))
})

const summary = computed(() => diffSummary(lines.value))

function lineClass(kind: 'same' | 'add' | 'remove'): string {
  if (kind === 'add') return 'bg-emerald-500/10 text-emerald-300'
  if (kind === 'remove') return 'bg-red-500/10 text-red-300'
  return 'text-ef-subdued'
}

function linePrefix(kind: 'same' | 'add' | 'remove'): string {
  if (kind === 'add') return '+'
  if (kind === 'remove') return '-'
  return ' '
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <EfEmptyState
      v-if="history.length < 2"
      icon="i-lucide-git-compare"
      title="Precisa de duas requisições"
      description="Navegue ou use o Repeater para registrar pelo menos duas requisições no histórico, depois selecione quais comparar."
    />
    <template v-else>
      <div class="grid grid-cols-2 gap-2">
        <label class="flex flex-col gap-1.5">
          <span class="text-xs font-medium text-ef-subdued">Lado A (base)</span>
          <select
            v-model="leftId"
            class="rounded-lg border border-ef-primary bg-ef-container-inset px-2 py-1.5 font-mono text-[11px] text-ef-secondary focus:outline-none focus:border-emerald-500/40"
          >
            <option value="">
              Selecione
            </option>
            <option
              v-for="entry in history"
              :key="entry.id"
              :value="entry.id"
            >
              {{ entryLabel(entry) }}
            </option>
          </select>
        </label>
        <label class="flex flex-col gap-1.5">
          <span class="text-xs font-medium text-ef-subdued">Lado B (comparar)</span>
          <select
            v-model="rightId"
            class="rounded-lg border border-ef-primary bg-ef-container-inset px-2 py-1.5 font-mono text-[11px] text-ef-secondary focus:outline-none focus:border-emerald-500/40"
          >
            <option value="">
              Selecione
            </option>
            <option
              v-for="entry in history"
              :key="entry.id"
              :value="entry.id"
            >
              {{ entryLabel(entry) }}
            </option>
          </select>
        </label>
      </div>

      <div
        v-if="canCompare"
        class="flex flex-col gap-2"
      >
        <p class="text-[11px] text-ef-subdued">
          <span class="text-emerald-300">+{{ summary.added }}</span>
          <span class="mx-1">/</span>
          <span class="text-red-300">-{{ summary.removed }}</span>
          <span class="ml-2">{{ summary.same }} iguais</span>
        </p>
        <div class="max-h-[18rem] overflow-auto rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-[11px] leading-relaxed">
          <div
            v-for="(line, index) in lines"
            :key="index"
            class="px-1 whitespace-pre-wrap break-words"
            :class="lineClass(line.kind)"
          >
            {{ linePrefix(line.kind) }} {{ line.text }}
          </div>
        </div>
      </div>
    </template>
  </div>
</template>
