<script setup lang="ts">
import { computed } from 'vue'

interface Cell {
  date: string
  count: number
}

const props = withDefaults(defineProps<{
  activity: Record<string, number>
  // Janela do heatmap em dias (default 365 = ~52 semanas, como no perfil).
  // O painel /progresso passa 84 (12 semanas).
  days?: number
}>(), { days: 365 })

// Linhas do grid: domingo no topo (igual ao GitHub). Rotulos so em seg/qua/sex.
const WEEKDAY_LABELS = ['', 'Seg', '', 'Qua', '', 'Sex', '']

const EMPTY_CELL: Cell = { date: '', count: -1 }

// Mapa evita acesso por indice em Record (object-injection do Codacy).
const activityMap = computed(() => new Map(Object.entries(props.activity)))

function toUtcDateStr(d: Date): string {
  return d.toISOString().split('T')[0] ?? ''
}

// Colunas = semanas (domingo -> sabado). Comeca no domingo <= (hoje - 364) pra
// toda coluna ser uma semana completa; a ultima semana e completada com celulas
// vazias.
const weeks = computed<Cell[][]>(() => {
  const result: Cell[][] = []
  const today = new Date()
  const start = new Date(today)
  start.setDate(start.getDate() - (props.days - 1))
  start.setDate(start.getDate() - start.getDay())

  let week: Cell[] = []
  const cursor = new Date(start)
  while (cursor <= today) {
    const date = toUtcDateStr(cursor)
    week.push({ date, count: activityMap.value.get(date) ?? 0 })
    if (cursor.getDay() === 6) {
      result.push(week)
      week = []
    }
    cursor.setDate(cursor.getDate() + 1)
  }
  if (week.length > 0) {
    while (week.length < 7) week.push(EMPTY_CELL)
    result.push(week)
  }
  return result
})

// Rotulos de mes com colspan = quantas semanas aquele mes ocupa, pelo mes do
// domingo de cada semana. Com colspan o alinhamento com as colunas e exato.
const monthSpans = computed(() => {
  const spans: { label: string, span: number, key: number }[] = []
  for (const week of weeks.value) {
    const ref = week.find(c => c.date)
    if (!ref) continue
    const d = new Date(`${ref.date}T12:00:00`)
    const key = d.getFullYear() * 12 + d.getMonth()
    const last = spans.at(-1)
    if (last && last.key === key) {
      last.span += 1
    } else {
      spans.push({ label: d.toLocaleDateString('pt-BR', { month: 'short' }), span: 1, key })
    }
  }
  return spans
})

// Transpoe as colunas (semanas) em 7 linhas (dias da semana) pro <tbody>, sem
// acesso por indice variavel nem non-null assertion.
const weekdayRows = computed(() => WEEKDAY_LABELS.map((label, weekday) => ({
  label,
  cells: weeks.value.map(week => week.at(weekday) ?? EMPTY_CELL)
})))

function getColor(count: number): string {
  if (count < 0) return 'transparent'
  if (count === 0) return '#161b22'
  if (count <= 2) return '#0e4429'
  if (count <= 4) return '#006d32'
  if (count <= 6) return '#26a641'
  return '#39d353'
}

function getTooltip(cell: Cell): string {
  if (!cell.date) return ''
  const d = new Date(`${cell.date}T12:00:00`)
  const formatted = d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', year: 'numeric' })
  if (cell.count === 0) return `Sem atividade em ${formatted}`
  return `${cell.count} ${cell.count === 1 ? 'atividade' : 'atividades'} em ${formatted}`
}
</script>

<template>
  <div class="overflow-x-auto">
    <table
      class="border-separate"
      style="border-spacing: 3px"
    >
      <thead>
        <tr>
          <td class="w-7" />
          <td
            v-for="(m, mi) in monthSpans"
            :key="mi"
            :colspan="m.span"
            class="text-[10px] font-normal text-white/30 text-left align-bottom pb-1"
          >
            {{ m.label }}
          </td>
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="(row, ri) in weekdayRows"
          :key="ri"
        >
          <td class="text-[10px] text-white/30 text-right pr-1 align-middle">
            {{ row.label }}
          </td>
          <td
            v-for="(cell, ci) in row.cells"
            :key="ci"
          >
            <div
              :title="getTooltip(cell)"
              class="w-[12px] h-[12px] rounded-[2px] transition-colors"
              :style="{ backgroundColor: getColor(cell.count) }"
            />
          </td>
        </tr>
      </tbody>
    </table>

    <div class="flex items-center gap-1 justify-end mt-2">
      <span class="text-[10px] text-white/30">Menos</span>
      <div
        class="w-[12px] h-[12px] rounded-[2px]"
        style="background-color: #161b22"
      />
      <div
        class="w-[12px] h-[12px] rounded-[2px]"
        style="background-color: #0e4429"
      />
      <div
        class="w-[12px] h-[12px] rounded-[2px]"
        style="background-color: #006d32"
      />
      <div
        class="w-[12px] h-[12px] rounded-[2px]"
        style="background-color: #26a641"
      />
      <div
        class="w-[12px] h-[12px] rounded-[2px]"
        style="background-color: #39d353"
      />
      <span class="text-[10px] text-white/30">Mais</span>
    </div>
  </div>
</template>
