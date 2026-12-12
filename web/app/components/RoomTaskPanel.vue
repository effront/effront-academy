<script setup lang="ts">
interface RoomQuestion {
  id: string
  text: string
  type: 'text' | 'flag' | 'no_answer'
  hint?: string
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

const revealedHints = ref<Set<string>>(new Set())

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

function toggleHint(questionId: string) {
  const s = new Set(revealedHints.value)
  if (s.has(questionId)) {
    s.delete(questionId)
  } else {
    s.add(questionId)
  }
  revealedHints.value = s
}

const completedCount = computed(() =>
  props.task.questions.filter(q => isCorrect(q.id)).length
)
</script>

<template>
  <div class="rounded-xl border border-white/[0.08] bg-white/[0.02] overflow-hidden">
    <!-- Task header -->
    <div class="px-5 py-3.5 border-b border-white/[0.06] bg-white/[0.02] flex items-center justify-between">
      <div class="flex items-center gap-3">
        <span class="text-[10px] font-bold text-white/20 uppercase tracking-widest">
          Task {{ taskIndex + 1 }}
        </span>
        <span class="w-px h-3.5 bg-white/[0.08]" />
        <span class="text-sm font-medium text-white/70">{{ task.title }}</span>
      </div>
      <span class="text-[10px] font-mono text-white/25 tabular-nums">
        {{ completedCount }}/{{ task.questions.length }}
      </span>
    </div>

    <!-- Questions -->
    <div class="divide-y divide-white/[0.04]">
      <div
        v-for="(question, qi) in task.questions"
        :key="question.id"
        class="px-5 py-4"
      >
        <!-- Question text -->
        <p class="text-sm text-white/60 leading-relaxed mb-3">
          <span class="text-white/25 font-mono text-sm mr-2">{{ qi + 1 }}.</span>
          {{ question.text }}
        </p>

        <!-- Hint (expandable) -->
        <div
          v-if="question.hint && !isCorrect(question.id)"
          class="mb-3"
        >
          <button
            class="flex items-center gap-1.5 text-[11px] text-white/20 hover:text-white/40 transition-colors"
            @click="toggleHint(question.id)"
          >
            <UIcon
              :name="revealedHints.has(question.id) ? 'i-lucide-eye-off' : 'i-lucide-eye'"
              class="w-3 h-3"
            />
            {{ revealedHints.has(question.id) ? 'Ocultar dica' : 'Ver dica' }}
          </button>
          <p
            v-if="revealedHints.has(question.id)"
            class="mt-1.5 text-xs text-white/30 pl-4 border-l border-white/[0.06]"
          >
            {{ question.hint }}
          </p>
        </div>

        <!-- No answer type -->
        <div
          v-if="question.type === 'no_answer'"
          class="flex items-center gap-3"
        >
          <div
            class="flex-1 px-3 py-2 rounded-lg bg-white/[0.03] border border-white/[0.06] text-xs text-white/20 italic"
          >
            Nenhuma resposta necessária
          </div>
          <button
            v-if="!isCorrect(question.id)"
            class="px-4 py-2 rounded-lg bg-white/[0.04] border border-white/[0.08] text-xs font-medium text-white/50 hover:text-white hover:bg-white/[0.08] hover:border-white/[0.14] transition-colors"
            :disabled="submitting[question.id]"
            @click="handleSubmit(question)"
          >
            <UIcon
              v-if="submitting[question.id]"
              name="i-lucide-loader-2"
              class="w-3.5 h-3.5 animate-spin"
            />
            <span v-else>Completar</span>
          </button>
          <div
            v-else
            class="flex items-center gap-1.5"
          >
            <UIcon
              name="i-lucide-check"
              class="w-3.5 h-3.5 text-emerald-400"
            />
            <span class="text-xs text-emerald-400/70">Concluído</span>
          </div>
        </div>

        <!-- Text / Flag input -->
        <div
          v-else
          class="flex items-center gap-2"
        >
          <div
            class="flex-1 flex items-center rounded-md border transition-colors"
            :class="isCorrect(question.id)
              ? 'border-emerald-500/30 bg-emerald-500/5'
              : isWrong(question.id)
                ? 'border-red-500/20 bg-red-500/5'
                : 'border-white/[0.08] focus-within:border-white/[0.14] bg-white/[0.03]'"
          >
            <input
              v-model="answers[question.id]"
              type="text"
              :placeholder="question.type === 'flag' ? 'Insira a flag' : 'Sua resposta'"
              :disabled="isCorrect(question.id)"
              class="flex-1 bg-transparent px-3 py-2 text-sm text-white placeholder-white/15 focus:outline-none disabled:opacity-40 disabled:cursor-not-allowed"
              style="font-family: 'JetBrains Mono', 'Fira Code', monospace; font-size: 0.8125rem"
              @keyup.enter="!isCorrect(question.id) && handleSubmit(question)"
            >
            <div
              v-if="isCorrect(question.id)"
              class="pr-3"
            >
              <UIcon
                name="i-lucide-check"
                class="w-4 h-4 text-emerald-400"
              />
            </div>
            <div
              v-else-if="isWrong(question.id)"
              class="pr-3"
            >
              <UIcon
                name="i-lucide-x"
                class="w-4 h-4 text-red-400/60"
              />
            </div>
          </div>

          <button
            v-if="!isCorrect(question.id)"
            class="px-4 py-2 rounded-lg bg-white/[0.04] border border-white/[0.08] text-xs font-medium text-white/50 hover:text-white hover:bg-white/[0.08] hover:border-white/[0.14] transition-colors disabled:opacity-30 disabled:cursor-not-allowed"
            :disabled="submitting[question.id] || !answers[question.id]?.trim()"
            @click="handleSubmit(question)"
          >
            <UIcon
              v-if="submitting[question.id]"
              name="i-lucide-loader-2"
              class="w-3.5 h-3.5 animate-spin"
            />
            <span v-else>Verificar</span>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>
