<script setup lang="ts">
interface QuestionProgress {
  id: string
  correct: boolean
  answered: boolean
}

interface TaskProgress {
  id: string
  title: string
  questions: QuestionProgress[]
}

const props = defineProps<{
  tasks: TaskProgress[]
  totalQuestions: number
  correctCount: number
}>()

const percent = computed(() => {
  if (props.totalQuestions === 0) return 0
  return Math.round((props.correctCount / props.totalQuestions) * 100)
})

const isComplete = computed(() => percent.value === 100)

function taskComplete(task: TaskProgress): boolean {
  return task.questions.length > 0 && task.questions.every(q => q.correct)
}

function taskPercent(task: TaskProgress): number {
  if (task.questions.length === 0) return 0
  const correct = task.questions.filter(q => q.correct).length
  return Math.round((correct / task.questions.length) * 100)
}

function segmentWidth(task: TaskProgress): string {
  if (props.totalQuestions === 0) return '0%'
  return `${(task.questions.length / props.totalQuestions) * 100}%`
}
</script>

<template>
  <div class="rounded-xl border border-white/[0.08] bg-white/[0.02] p-5">
    <!-- Header -->
    <div class="flex items-center justify-between mb-3">
      <div class="flex items-center gap-3">
        <UIcon
          name="i-lucide-target"
          class="w-4 h-4 text-emerald-400/60"
        />
        <span class="text-xs font-bold text-white/60">
          {{ correctCount }}/{{ totalQuestions }} questoes respondidas
        </span>
      </div>
      <div class="flex items-center gap-2">
        <span
          class="text-xs font-mono font-bold tabular-nums"
          :class="isComplete ? 'text-emerald-400' : 'text-white/40'"
        >
          {{ percent }}%
        </span>
        <span
          v-if="isComplete"
          class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full bg-emerald-500/10 border border-emerald-500/20"
        >
          <UIcon
            name="i-lucide-trophy"
            class="w-3 h-3 text-emerald-400"
          />
          <span class="text-[10px] font-bold tracking-widest uppercase text-emerald-400">Room completa</span>
        </span>
      </div>
    </div>

    <!-- Segmented progress bar -->
    <div class="flex gap-1 h-2 rounded-full overflow-hidden">
      <div
        v-for="task in tasks"
        :key="task.id"
        class="rounded-full overflow-hidden relative"
        :style="{ width: segmentWidth(task) }"
      >
        <!-- Background -->
        <div class="absolute inset-0 bg-white/[0.06]" />
        <!-- Fill -->
        <div
          class="absolute inset-y-0 left-0 rounded-full transition-all duration-500"
          :class="taskComplete(task) ? 'bg-emerald-500' : 'bg-emerald-500/40'"
          :style="{ width: `${taskPercent(task)}%` }"
        />
      </div>
    </div>

    <!-- Task labels -->
    <div class="flex gap-1 mt-2">
      <div
        v-for="(task, i) in tasks"
        :key="task.id"
        class="text-center overflow-hidden"
        :style="{ width: segmentWidth(task) }"
      >
        <span
          class="text-[9px] font-bold tracking-wider uppercase truncate block"
          :class="taskComplete(task) ? 'text-emerald-400/60' : 'text-white/20'"
        >
          T{{ i + 1 }}
        </span>
      </div>
    </div>
  </div>
</template>
