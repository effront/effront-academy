<script setup lang="ts">
// App do desktop que lista os objetivos do WebLab como um "arquivo" de notepad
// (objetivos.md): gutter de linhas, checklist em markdown e barra de status. So
// leitura dos dados declarativos do spec; o estado concluido vem derivado do
// historico (prop completed). Texto sempre escapado, nunca HTML.
import type { WebLabObjective } from '~/lib/weblab/types'

const props = defineProps<{ objectives: WebLabObjective[], completed?: Set<string> }>()

function isDone(obj: WebLabObjective): boolean {
  return props.completed?.has(obj.id) ?? false
}

function hintText(obj: WebLabObjective): string {
  if (obj.kind === 'discovery') return 'use o Fuzzer para descobrir a rota'
  const method = obj.assert.method ?? 'GET'
  const path = obj.assert.path ?? ''
  return path ? `${method} ${path}` : ''
}

interface ObjLine {
  kind: 'h' | 'blank' | 'task' | 'desc' | 'hint'
  text: string
  done?: boolean
}

const items = computed(() => props.objectives ?? [])
const doneCount = computed(() => items.value.filter(isDone).length)

const lines = computed<ObjLine[]>(() => {
  const out: ObjLine[] = [
    { kind: 'h', text: '# Objetivos do laboratório' },
    { kind: 'blank', text: '' }
  ]
  if (!items.value.length) {
    out.push({ kind: 'desc', text: 'Este laboratório não tem objetivos declarados.' })
    return out
  }
  for (const obj of items.value) {
    out.push({ kind: 'task', text: obj.title, done: isDone(obj) })
    if (obj.description) out.push({ kind: 'desc', text: obj.description })
    const hint = hintText(obj)
    if (hint) out.push({ kind: 'hint', text: hint })
    out.push({ kind: 'blank', text: '' })
  }
  return out
})
</script>

<template>
  <div class="ef-obj">
    <!-- Barra de titulo estilo notepad -->
    <div class="ef-obj__head">
      <UIcon
        name="i-lucide-file-text"
        class="w-3 h-3 ef-obj__head-icon"
      />
      <span class="ef-obj__head-name">objetivos.md</span>
      <span class="ef-obj__head-dot" />
    </div>

    <!-- Corpo: gutter de linhas + "codigo" -->
    <div class="ef-obj__body">
      <div class="ef-obj__gutter">
        <span
          v-for="(line, i) in lines"
          :key="`n-${i}`"
          class="ef-obj__num"
        >{{ i + 1 }}</span>
      </div>
      <div class="ef-obj__code">
        <p
          v-for="(line, i) in lines"
          :key="`l-${i}`"
          class="ef-obj__line"
          :class="[
            `ef-obj__line--${line.kind}`,
            { 'ef-obj__line--done': line.kind === 'task' && line.done }
          ]"
        >
          <template v-if="line.kind === 'task'">
            <span class="ef-obj__box">- [{{ line.done ? 'x' : ' ' }}]</span> {{ line.text }}
          </template>
          <template v-else-if="line.kind === 'desc'">
            &nbsp;&nbsp;&nbsp;&nbsp;{{ line.text }}
          </template>
          <template v-else-if="line.kind === 'hint'">
            &nbsp;&nbsp;&nbsp;&nbsp;# {{ line.text }}
          </template>
          <template v-else-if="line.kind === 'h'">
            {{ line.text }}
          </template>
          <template v-else>
&nbsp;
          </template>
        </p>
      </div>
    </div>

    <!-- Barra de status estilo notepad -->
    <div class="ef-obj__status">
      <span class="ef-obj__stat">{{ doneCount }}/{{ items.length }} concluídos</span>
      <div class="ef-obj__status-right">
        <span class="ef-obj__stat ef-obj__stat--dim">UTF-8</span>
        <span class="ef-obj__status-dot" />
        <span class="ef-obj__stat ef-obj__stat--dim">salvo</span>
      </div>
    </div>
  </div>
</template>

<style scoped>
.ef-obj {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
  background: #0c0c0c;
  border: 1px solid rgba(255, 255, 255, 0.06);
  border-radius: 6px;
  overflow: hidden;
  font-family: "Courier New", monospace;
}

.ef-obj__head {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 5px 10px;
  background: #1a1a1a;
  border-bottom: 1px solid rgba(255, 255, 255, 0.06);
  user-select: none;
}

.ef-obj__head-icon {
  color: rgba(255, 255, 255, 0.25);
}

.ef-obj__head-name {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.45);
}

.ef-obj__head-dot {
  width: 5px;
  height: 5px;
  margin-left: auto;
  border-radius: 50%;
  background: rgba(34, 197, 94, 0.5);
}

.ef-obj__body {
  display: flex;
  flex: 1;
  min-height: 0;
  overflow: auto;
}

.ef-obj__gutter {
  display: flex;
  flex-direction: column;
  padding: 8px 0;
  background: #0a0a0a;
  border-right: 1px solid rgba(255, 255, 255, 0.04);
  min-width: 34px;
}

.ef-obj__num {
  padding: 0 8px 0 4px;
  font-size: 11px;
  line-height: 1.7;
  text-align: right;
  color: rgba(255, 255, 255, 0.12);
}

.ef-obj__code {
  flex: 1;
  padding: 8px 10px;
  min-width: 0;
}

.ef-obj__line {
  font-size: 12px;
  line-height: 1.7;
  white-space: pre-wrap;
  word-break: break-word;
  color: rgba(255, 255, 255, 0.6);
}

.ef-obj__line--h {
  color: #7ff0ae;
  font-weight: 700;
}

.ef-obj__line--desc {
  color: rgba(255, 255, 255, 0.4);
}

.ef-obj__line--hint {
  color: rgba(139, 230, 182, 0.65);
}

.ef-obj__box {
  color: rgba(255, 255, 255, 0.3);
}

.ef-obj__line--done {
  color: rgba(255, 255, 255, 0.35);
  text-decoration: line-through;
  text-decoration-color: rgba(34, 197, 94, 0.5);
}

.ef-obj__line--done .ef-obj__box {
  color: #22c55e;
  text-decoration: none;
}

.ef-obj__status {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 3px 10px;
  background: #111;
  border-top: 1px solid rgba(255, 255, 255, 0.04);
}

.ef-obj__status-right {
  display: flex;
  align-items: center;
  gap: 8px;
}

.ef-obj__stat {
  font-size: 10px;
  color: rgba(139, 230, 182, 0.7);
}

.ef-obj__stat--dim {
  color: rgba(255, 255, 255, 0.15);
}

.ef-obj__status-dot {
  width: 4px;
  height: 4px;
  border-radius: 50%;
  background: rgba(34, 197, 94, 0.5);
}
</style>
