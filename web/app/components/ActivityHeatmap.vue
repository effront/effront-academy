<script setup lang="ts">
const props = defineProps<{
  activity: Record<string, number>
}>()

const weeks = computed(() => {
  const result: { date: string, count: number, day: number }[][] = []
  const today = new Date()
  const start = new Date(today)
  start.setDate(start.getDate() - 364)

  let currentWeek: { date: string, count: number, day: number }[] = []

  const padStart = start.getDay()
  for (let i = 0; i < padStart; i++) {
    currentWeek.push({ date: '', count: -1, day: i })
  }

  for (let d = new Date(start); d <= today; d.setDate(d.getDate() + 1)) {
    const dateStr = d.toISOString().split('T')[0]!
    const count = props.activity[dateStr] ?? 0
    currentWeek.push({ date: dateStr, count, day: d.getDay() })

    if (d.getDay() === 6 || d.getTime() === today.getTime()) {
      result.push(currentWeek)
      currentWeek = []
    }
  }

  if (currentWeek.length > 0) {
    result.push(currentWeek)
  }

  return result
})

const months = computed(() => {
  const labels: { label: string, col: number }[] = []
  const today = new Date()
  const start = new Date(today)
  start.setDate(start.getDate() - 364)

  let lastMonth = -1
  let col = 0

  for (let d = new Date(start); d <= today; d.setDate(d.getDate() + 7)) {
    const month = d.getMonth()
    if (month !== lastMonth) {
      labels.push({
        label: d.toLocaleDateString('pt-BR', { month: 'short' }),
        col
      })
      lastMonth = month
    }
    col++
  }

  return labels
})

function getColor(count: number): string {
  if (count < 0) return 'transparent'
  if (count === 0) return '#161b22'
  if (count <= 2) return '#0e4429'
  if (count <= 4) return '#006d32'
  if (count <= 6) return '#26a641'
  return '#39d353'
}

function getTooltip(cell: { date: string, count: number }): string {
  if (!cell.date) return ''
  const d = new Date(cell.date + 'T12:00:00')
  const formatted = d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', year: 'numeric' })
  if (cell.count === 0) return `Sem atividade em ${formatted}`
  return `${cell.count} ${cell.count === 1 ? 'atividade' : 'atividades'} em ${formatted}`
}
</script>

<template>
  <div class="overflow-x-auto">
    <div class="inline-flex flex-col gap-1">
      <div class="flex gap-[3px] pl-8 mb-1">
        <span
          v-for="m in months"
          :key="m.col"
          class="text-[10px] text-white/30"
          :style="{ position: 'relative', left: `${m.col * 15}px` }"
        >
          {{ m.label }}
        </span>
      </div>

      <div class="flex gap-[3px]">
        <div class="flex flex-col gap-[3px] justify-end pr-2">
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">seg</span>
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">&nbsp;</span>
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">qua</span>
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">&nbsp;</span>
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">sex</span>
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">&nbsp;</span>
          <span class="text-[10px] text-white/30 h-[12px] leading-[12px]">&nbsp;</span>
        </div>

        <div
          v-for="(week, wi) in weeks"
          :key="wi"
          class="flex flex-col gap-[3px]"
        >
          <div
            v-for="(cell, ci) in week"
            :key="ci"
            :title="getTooltip(cell)"
            class="w-[12px] h-[12px] rounded-[2px] transition-colors"
            :style="{ backgroundColor: getColor(cell.count) }"
          />
        </div>
      </div>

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
  </div>
</template>
