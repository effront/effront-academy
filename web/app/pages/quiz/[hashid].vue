<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const route = useRoute()
const router = useRouter()
const { $api } = useApi()
const toast = useToast()

const hashid = route.params.hashid as string

interface Choice {
  id: string
  text: string
}

interface Question {
  id: string
  text: string
  question_type: string
  choices: Choice[]
}

interface Quiz {
  hashid: string
  title: string
  description: string | null
  passing_score: number
  questions: Question[]
}

interface AttemptAnswer {
  question_id: string
  choice_id: string
  correct: boolean
}

interface Attempt {
  id: string
  score: number
  passed: boolean
  submitted_at: string
  answers: AttemptAnswer[]
}

const { data: quiz, error } = await useAsyncData(`quiz-${hashid}`, () =>
  $api<Quiz>(`/v1/quizzes/${hashid}`)
)

if (error.value || !quiz.value) {
  throw createError({ statusCode: 404, message: 'Quiz não encontrado' })
}

const { data: pastAttempts } = useAsyncData(`quiz-attempts-${hashid}`, () =>
  $api<Attempt[]>(`/v1/quizzes/${hashid}/attempts`),
{ default: () => [], server: false }
)

const selectedAnswers = ref<Record<string, string>>({})
const submitting = ref(false)
const result = ref<Attempt | null>(null)

async function submitQuiz() {
  if (!quiz.value) return

  const unanswered = quiz.value.questions.filter(q => !selectedAnswers.value[q.id])
  if (unanswered.length > 0) {
    toast.add({ title: `Responda todas as ${unanswered.length} perguntas restantes`, color: 'warning' })
    return
  }

  submitting.value = true
  try {
    const answers = Object.entries(selectedAnswers.value).map(([question_id, choice_id]) => ({
      question_id,
      choice_id
    }))

    const attempt = await $api<Attempt>(`/v1/quizzes/${hashid}/attempts`, {
      method: 'POST',
      body: { answers }
    })

    result.value = attempt
    toast.add({
      title: attempt.passed ? 'Aprovado!' : 'Não atingiu a nota mínima',
      color: attempt.passed ? 'success' : 'error'
    })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    toast.add({ title: err?.data?.error?.message || 'Erro ao enviar', color: 'error' })
  } finally {
    submitting.value = false
  }
}

function isCorrect(questionId: string): boolean | null {
  if (!result.value) return null
  const answer = result.value.answers.find(a => a.question_id === questionId)
  return answer?.correct ?? null
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR', { day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' })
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
        {{ quiz?.title }}
      </h1>
      <p
        v-if="quiz?.description"
        class="text-sm text-neutral-500 max-w-prose leading-relaxed mb-3"
      >
        {{ quiz.description }}
      </p>
      <div class="flex items-center gap-3 mb-8">
        <span class="text-[10.5px] font-bold tracking-widest uppercase text-white/45">
          {{ quiz?.questions?.length }} {{ (quiz?.questions?.length || 0) === 1 ? 'questão' : 'questões' }}
        </span>
        <span class="text-[10.5px] text-white/30">
          Nota mínima: {{ quiz?.passing_score }}%
        </span>
      </div>

      <USeparator class="mb-8" />

      <div
        v-if="result"
        class="mb-8 p-6 rounded-md border"
        :class="result.passed ? 'bg-green-950/30 border-green-800' : 'bg-red-950/30 border-red-800'"
      >
        <div class="flex items-center justify-between flex-wrap gap-4">
          <div>
            <p
              class="text-2xl font-extrabold tabular-nums"
              :class="result.passed ? 'text-green-400' : 'text-red-400'"
            >
              {{ result.score }}%
            </p>
            <p
              class="text-sm mt-1"
              :class="result.passed ? 'text-green-400/70' : 'text-red-400/70'"
            >
              {{ result.passed ? 'Aprovado!' : 'Tente novamente' }}
            </p>
          </div>
          <div class="flex items-center gap-3">
            <UButton
              label="Ver detalhes"
              color="neutral"
              variant="ghost"
              size="sm"
              :to="`/quiz/resultado/${result.id}`"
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

      <div class="flex flex-col gap-6">
        <div
          v-for="(question, qi) in quiz?.questions"
          :key="question.id"
          class="p-6 bg-white/[0.03] border rounded-md"
          :class="{
            'border-green-800': isCorrect(question.id) === true,
            'border-red-800': isCorrect(question.id) === false,
            'border-white/[0.08]': isCorrect(question.id) === null
          }"
        >
          <p class="text-sm font-bold text-white mb-4">
            <span class="text-white/30 mr-2">{{ qi + 1 }}.</span>
            {{ question.text }}
          </p>

          <div class="flex flex-col gap-2">
            <label
              v-for="choice in question.choices"
              :key="choice.id"
              class="flex items-center gap-3 p-3 rounded-md border border-white/[0.08] cursor-pointer transition-colors"
              :class="{
                'border-white/30 bg-white/[0.05]': selectedAnswers[question.id] === choice.id && !result,
                'border-green-700 bg-green-950/20': result && result.answers.find(a => a.question_id === question.id && a.choice_id === choice.id && a.correct),
                'border-red-700 bg-red-950/20': result && result.answers.find(a => a.question_id === question.id && a.choice_id === choice.id && !a.correct),
                'hover:border-white/20': !result
              }"
            >
              <input
                v-model="selectedAnswers[question.id]"
                type="radio"
                :name="`q-${question.id}`"
                :value="choice.id"
                :disabled="!!result"
                class="accent-white"
              >
              <span class="text-sm text-neutral-300">{{ choice.text }}</span>
            </label>
          </div>
        </div>
      </div>

      <div class="mt-8 flex items-center justify-between">
        <div v-if="!result">
          <p class="text-sm text-white/42 mb-3">
            {{ Object.keys(selectedAnswers).length }} de {{ quiz?.questions?.length || 0 }} respondidas
          </p>
          <UButton
            label="Enviar respostas"
            color="neutral"
            variant="solid"
            size="lg"
            :loading="submitting"
            @click="submitQuiz"
          />
        </div>
        <div
          v-else
          class="flex items-center gap-3 ml-auto"
        >
          <UButton
            label="Voltar para a aula"
            color="neutral"
            variant="outline"
            size="sm"
            @click="router.back()"
          />
        </div>
      </div>

      <div
        v-if="pastAttempts?.length"
        class="mt-12"
      >
        <USeparator class="mb-6" />
        <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-4">
          Tentativas anteriores
        </p>
        <div class="flex flex-col gap-2">
          <div
            v-for="attempt in pastAttempts"
            :key="attempt.id"
            class="flex items-center justify-between p-3 bg-white/[0.03] border border-white/[0.08] rounded-md"
          >
            <span
              class="text-sm tabular-nums"
              :class="attempt.passed ? 'text-green-400' : 'text-red-400'"
            >
              {{ attempt.score }}%
            </span>
            <span
              class="text-[10.5px] font-bold tracking-widest uppercase"
              :class="attempt.passed ? 'text-green-400' : 'text-red-400'"
            >
              {{ attempt.passed ? 'Aprovado' : 'Reprovado' }}
            </span>
            <span class="text-xs text-neutral-500 tabular-nums">
              {{ formatDate(attempt.submitted_at) }}
            </span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
