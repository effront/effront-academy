<script setup lang="ts">
interface RoomQuestion {
  id: string
  text: string
  type: 'text' | 'flag' | 'no_answer'
}

interface RoomTask {
  id: string
  title: string
  questions: RoomQuestion[]
}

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
  task: RoomTask
  taskIndex: number
  taskProgress: TaskProgress | undefined
  submitting: Record<string, boolean>
}>()

const answers = defineModel<Record<string, string>>('answers', { required: true })

const emit = defineEmits<{
  submit: [payload: { taskId: string, questionId: string, answer: string }]
}>()

function getQuestionProgress(questionId: string): QuestionProgress | undefined {
  return props.taskProgress?.questions.find(q => q.id === questionId)
}

function isCorrect(questionId: string): boolean {
  const qp = getQuestionProgress(questionId)
  return !!qp?.answered && !!qp?.correct
}

function isWrong(questionId: string): boolean {
  const qp = getQuestionProgress(questionId)
  return !!qp?.answered && !qp?.correct
}

function handleSubmit(question: RoomQuestion) {
  const answer = question.type === 'no_answer' ? '' : (answers.value[question.id] || '')
  emit('submit', { taskId: props.task.id, questionId: question.id, answer })
}

function inputBorderClass(questionId: string): string {
  if (isCorrect(questionId)) return 'border-emerald-500/50 bg-emerald-500/5'
  if (isWrong(questionId)) return 'border-red-500/40 bg-red-500/5'
  return 'border-white/[0.08] focus-within:border-white/[0.2]'
}
</script>

<template>
  <div class="rounded-xl border border-white/[0.08] bg-white/[0.02] overflow-hidden">
    <!-- Task header -->
    <div class="flex items-center gap-3 px-5 py-4 border-b border-white/[0.06] border-l-[3px] border-l-emerald-500">
      <span class="text-xs font-bold tracking-widest uppercase text-emerald-400/70">
        Task {{ taskIndex + 1 }}
      </span>
      <span class="text-white/15">-</span>
      <span class="text-sm font-bold text-white">{{ task.title }}</span>
    </div>

    <!-- Questions -->
    <div class="p-5 space-y-4">
      <div
        v-for="(question, qi) in task.questions"
        :key="question.id"
        class="rounded-lg p-4 bg-white/[0.03] border transition-colors"
        :class="isCorrect(question.id)
          ? 'border-emerald-500/30'
          : isWrong(question.id)
            ? 'border-red-500/20'
            : 'border-white/[0.08]'"
      >
        <!-- Question text -->
        <div class="flex items-start gap-3 mb-3">
          <span class="text-[10px] font-bold tracking-widest text-white/20 mt-0.5 shrink-0 tabular-nums">
            Q{{ qi + 1 }}
          </span>
          <p class="text-sm text-white/70 leading-relaxed">
            {{ question.text }}
          </p>
        </div>

        <!-- No answer type -->
        <div
          v-if="question.type === 'no_answer'"
          class="flex items-center gap-3"
        >
          <button
            v-if="!isCorrect(question.id)"
            class="flex items-center justify-center gap-2 px-4 py-2 rounded-lg border border-emerald-500/30 text-xs font-bold text-emerald-400/80 hover:text-emerald-400 hover:border-emerald-500/50 hover:bg-emerald-500/5 transition-all"
            :disabled="submitting[question.id]"
            @click="handleSubmit(question)"
          >
            <UIcon
              v-if="submitting[question.id]"
              name="i-lucide-loader-2"
              class="w-3.5 h-3.5 animate-spin"
            />
            <UIcon
              v-else
              name="i-lucide-check-circle"
              class="w-3.5 h-3.5"
            />
            Completar
          </button>
          <div
            v-else
            class="flex items-center gap-2"
          >
            <UIcon
              name="i-lucide-circle-check"
              class="w-4 h-4 text-emerald-400"
            />
            <span class="text-xs font-bold text-emerald-400/70">Concluido</span>
          </div>
        </div>

        <!-- Text / Flag input -->
        <div
          v-else
          class="flex items-center gap-2"
        >
          <div
            class="flex-1 flex items-center rounded-lg border transition-colors"
            :class="inputBorderClass(question.id)"
          >
            <input
              v-model="answers[question.id]"
              type="text"
              :placeholder="question.type === 'flag' ? 'Digite a flag...' : 'Sua resposta...'"
              :disabled="isCorrect(question.id)"
              class="flex-1 bg-transparent px-3 py-2 text-sm text-white placeholder-white/20 focus:outline-none disabled:opacity-50 disabled:cursor-not-allowed"
              style="font-family: 'JetBrains Mono', 'Fira Code', monospace"
              @keyup.enter="!isCorrect(question.id) && handleSubmit(question)"
            >
            <!-- Status icon inside input -->
            <div
              v-if="isCorrect(question.id)"
              class="pr-3"
            >
              <UIcon
                name="i-lucide-circle-check"
                class="w-4 h-4 text-emerald-400"
              />
            </div>
            <div
              v-else-if="isWrong(question.id)"
              class="pr-3"
            >
              <UIcon
                name="i-lucide-x-circle"
                class="w-4 h-4 text-red-400"
              />
            </div>
          </div>

          <button
            v-if="!isCorrect(question.id)"
            class="flex items-center justify-center gap-2 px-4 py-2 rounded-lg bg-emerald-500/10 border border-emerald-500/20 text-xs font-bold text-emerald-400/80 hover:text-emerald-400 hover:border-emerald-500/40 hover:bg-emerald-500/15 transition-all disabled:opacity-40 disabled:cursor-not-allowed"
            :disabled="submitting[question.id] || !answers[question.id]?.trim()"
            @click="handleSubmit(question)"
          >
            <UIcon
              v-if="submitting[question.id]"
              name="i-lucide-loader-2"
              class="w-3.5 h-3.5 animate-spin"
            />
            Verificar
          </button>
        </div>
      </div>
    </div>
  </div>
</template>
