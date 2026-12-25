<script setup lang="ts">
// App "Objetivos" do lab real, no mesmo estilo notepad do ObjectivesApp do WebLab
// (objetivos.md: gutter de linhas, checklist em markdown, barra de status). O
// progresso e local (marca/desmarca no cliente), serve de guia e nao vale nota.
// Texto sempre escapado, nunca HTML.
import { computed, ref } from 'vue'

const props = defineProps<{ items: string[] }>()

const checked = ref<Set<number>>(new Set())

interface ObjLine {
  kind: 'h' | 'blank' | 'task' | 'empty'
  text: string
  task?: number
}

const lines = computed<ObjLine[]>(() => {
  const out: ObjLine[] = [
    { kind: 'h', text: '# Objetivos do laboratório' },
    { kind: 'blank', text: '' }
  ]
  if (!props.items.length) {
    out.push({ kind: 'empty', text: 'Este laboratório não tem objetivos declarados.' })
    return out
  }
  props.items.forEach((item, i) => {
    out.push({ kind: 'task', text: item, task: i })
    out.push({ kind: 'blank', text: '' })
  })
  return out
})

const doneCount = computed(() => checked.value.size)

function isDone(i?: number): boolean {
  return i !== undefined && checked.value.has(i)
}

function toggle(i?: number): void {
  if (i === undefined) return
  const next = new Set(checked.value)
  if (next.has(i)) next.delete(i)
  else next.add(i)
  checked.value = next
}
</script>

<template>
  <div class="ef-obj">
    <div class="ef-obj__head">
      <UIcon
        name="i-lucide-file-text"
        class="w-3 h-3 ef-obj__head-icon"
      />
      <span class="ef-obj__head-name">objetivos.md</span>
      <span class="ef-obj__head-dot" />
    </div>

    <div class="ef-obj__body">
      <div class="ef-obj__gutter">
        <span
          v-for="(line, i) in lines"
          :key="`n-${i}`"
          class="ef-obj__num"
        >{{ i + 1 }}</span>
      </div>
      <div class="ef-obj__code">
        <template
          v-for="(line, i) in lines"
          :key="`l-${i}`"
        >
          <button
            v-if="line.kind === 'task'"
            type="button"
            class="ef-obj__line ef-obj__line--task"
            :class="{ 'ef-obj__line--done': isDone(line.task) }"
            @click="toggle(line.task)"
          >
            <span class="ef-obj__box">- [{{ isDone(line.task) ? 'x' : ' ' }}]</span> {{ line.text }}
          </button>
          <p
            v-else
            class="ef-obj__line"
            :class="`ef-obj__line--${line.kind}`"
          >
            <template v-if="line.kind === 'h' || line.kind === 'empty'">
              {{ line.text }}
            </template>
            <template v-else>
              &nbsp;
            </template>
          </p>
        </template>
      </div>
    </div>

    <div class="ef-obj__status">
      <span class="ef-obj__stat">{{ doneCount }}/{{ props.items.length }} concluídos</span>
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
  display: block;
  width: 100%;
  margin: 0;
  padding: 0;
  font-family: "Courier New", monospace;
  font-size: 12px;
  line-height: 1.7;
  text-align: left;
  white-space: pre-wrap;
  word-break: break-word;
  color: rgba(255, 255, 255, 0.6);
}

.ef-obj__line--task {
  background: none;
  border: none;
  cursor: pointer;
}

.ef-obj__line--task:hover {
  color: rgba(255, 255, 255, 0.9);
}

.ef-obj__line--h {
  color: #7ff0ae;
  font-weight: 700;
}

.ef-obj__line--empty {
  color: rgba(255, 255, 255, 0.4);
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
  font-size: 11px;
  color: rgba(255, 255, 255, 0.4);
}

.ef-obj__stat--dim {
  color: rgba(255, 255, 255, 0.2);
}

.ef-obj__status-dot {
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: rgba(34, 197, 94, 0.5);
}
</style>
