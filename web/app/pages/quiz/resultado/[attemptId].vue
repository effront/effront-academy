<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const route = useRoute()
const router = useRouter()
const { $api } = useApi()

const attemptId = route.params.attemptId as string

interface Choice {
  id: string
  text: string
}

interface Question {
  id: string
  text: string
  choices: Choice[]
}

interface AttemptAnswer {
  question_id: string
  choice_id: string
  correct_choice_id: string
  correct: boolean
}

interface AttemptDetail {
  id: string
  score: number
  passed: boolean
  xp_earned: number
  submitted_at: string
  quiz: {
    hashid: string
    title: string
    passing_score: number
    questions: Question[]
  }
  answers: AttemptAnswer[]
}

const { data: attempt, error } = await useAsyncData(`attempt-${attemptId}`, () =>
  $api<AttemptDetail>(`/v1/quiz_attempts/${attemptId}`)
)

if (error.value || !attempt.value) {
  throw createError({ statusCode: 404, message: 'Tentativa não encontrada' })
}

function getAnswer(questionId: string) {
  return attempt.value?.answers.find(a => a.question_id === questionId) || null
}

function getChoiceText(question: Question, choiceId: string) {
  return question.choices.find(c => c.id === choiceId)?.text || ''
}

const correctCount = computed(() =>
  (attempt.value?.answers || []).filter(a => a.correct).length
)

const totalCount = computed(() =>
  attempt.value?.quiz?.questions?.length || 0
)

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })
}
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-3xl mx-auto">
      <button
        class="text-xs font-bold text-white/42 hover:text-white/60 mb-6 inline-block"
        @click="router.back()"
      >
        &larr; Voltar
      </button>

      <h1 class="text-3xl font-bold tracking-tight text-white mb-2">
        {{ attempt?.quiz?.title }}
      </h1>
      <p class="text-sm text-neutral-500 mb-8">
        Resultado da tentativa de {{ attempt?.submitted_at ? formatDate(attempt.submitted_at) : '' }}
      </p>

      <USeparator class="mb-8" />

      <!-- Result summary -->
      <div
        class="mb-8 p-6 rounded-md border"
        :class="attempt?.passed ? 'bg-green-950/30 border-green-800' : 'bg-red-950/30 border-red-800'"
      >
        <div class="flex items-center justify-between flex-wrap gap-4">
          <div>
            <p
              class="text-3xl font-extrabold tabular-nums"
              :class="attempt?.passed ? 'text-green-400' : 'text-red-400'"
            >
              {{ attempt?.score }}%
            </p>
            <p class="text-sm mt-1" :class="attempt?.passed ? 'text-green-400/70' : 'text-red-400/70'">
              {{ attempt?.passed ? 'Aprovado' : 'Reprovado' }}
            </p>
            <p class="text-xs text-white/30 mt-2">
              {{ correctCount }} de {{ totalCount }} corretas - nota mínima: {{ attempt?.quiz?.passing_score }}%
            </p>
          </div>
          <div class="flex flex-col items-end gap-2">
            <span v-if="attempt?.passed && attempt.xp_earned" class="text-lg font-bold text-green-400 tabular-nums">
              +{{ attempt.xp_earned }}xp
            </span>
            <UButton
              v-if="!attempt?.passed"
              label="Tentar novamente"
              color="neutral"
              variant="outline"
              size="sm"
              :to="`/quiz/${attempt?.quiz?.hashid}`"
            />
          </div>
        </div>
      </div>

      <!-- Questions with answers -->
      <div class="flex flex-col gap-6">
        <div
          v-for="(question, qi) in attempt?.quiz?.questions"
          :key="question.id"
          class="p-6 bg-white/[0.03] border rounded-md"
          :class="getAnswer(question.id)?.correct ? 'border-green-900/50' : 'border-red-900/50'"
        >
          <div class="flex items-start justify-between gap-2 mb-4">
            <p class="text-sm font-bold text-white">
              <span class="text-white/30 mr-2">{{ qi + 1 }}.</span>
              {{ question.text }}
            </p>
            <span
              class="text-[10px] font-bold tracking-widest uppercase flex-shrink-0"
              :class="getAnswer(question.id)?.correct ? 'text-green-400' : 'text-red-400'"
            >
              {{ getAnswer(question.id)?.correct ? 'Correto' : 'Incorreto' }}
            </span>
          </div>

          <div class="flex flex-col gap-2">
            <div
              v-for="choice in question.choices"
              :key="choice.id"
              class="flex items-center gap-3 p-3 rounded-md border transition-colors"
              :class="{
                'border-green-700 bg-green-950/20': getAnswer(question.id)?.correct_choice_id === choice.id,
                'border-red-700 bg-red-950/20': getAnswer(question.id)?.choice_id === choice.id && !getAnswer(question.id)?.correct,
                'border-white/[0.08]': getAnswer(question.id)?.correct_choice_id !== choice.id && !(getAnswer(question.id)?.choice_id === choice.id && !getAnswer(question.id)?.correct)
              }"
            >
              <div
                class="w-4 h-4 rounded-full border-2 flex-shrink-0 flex items-center justify-center"
                :class="{
                  'border-green-400 bg-green-400': getAnswer(question.id)?.correct_choice_id === choice.id,
                  'border-red-400 bg-red-400': getAnswer(question.id)?.choice_id === choice.id && !getAnswer(question.id)?.correct,
                  'border-white/20': getAnswer(question.id)?.correct_choice_id !== choice.id && !(getAnswer(question.id)?.choice_id === choice.id && !getAnswer(question.id)?.correct)
                }"
              >
                <div
                  v-if="getAnswer(question.id)?.correct_choice_id === choice.id || (getAnswer(question.id)?.choice_id === choice.id && !getAnswer(question.id)?.correct)"
                  class="w-1.5 h-1.5 rounded-full bg-black"
                />
              </div>
              <span class="text-sm text-neutral-300">{{ choice.text }}</span>
              <span
                v-if="getAnswer(question.id)?.correct_choice_id === choice.id"
                class="ml-auto text-[10px] font-bold tracking-widest uppercase text-green-400"
              >
                Resposta correta
              </span>
              <span
                v-if="getAnswer(question.id)?.choice_id === choice.id && !getAnswer(question.id)?.correct"
                class="ml-auto text-[10px] font-bold tracking-widest uppercase text-red-400"
              >
                Sua resposta
              </span>
            </div>
          </div>
        </div>
      </div>

      <!-- Bottom actions -->
      <div class="mt-8 flex items-center justify-end gap-3">
        <UButton
          v-if="!attempt?.passed"
          label="Tentar novamente"
          color="neutral"
          variant="solid"
          size="sm"
          :to="`/quiz/${attempt?.quiz?.hashid}`"
        />
        <UButton
          label="Voltar para a aula"
          color="neutral"
          variant="outline"
          size="sm"
          @click="router.back()"
        />
      </div>
    </div>
  </div>
</template>
