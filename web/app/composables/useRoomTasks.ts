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

interface RoomProgress {
  room_mode: boolean
  total_questions: number
  correct_count: number
  tasks: TaskProgress[]
}

export function useRoomTasks(lessonHashid: string) {
  const { $api } = useApi()
  const progress = ref<RoomProgress | null>(null)
  const submitting = ref<Record<string, boolean>>({})
  const answers = ref<Record<string, string>>({})

  async function loadProgress() {
    try {
      progress.value = await $api<RoomProgress>(`/v1/lessons/${lessonHashid}/tasks/progress`)
    } catch {}
  }

  async function submitAnswer(taskId: string, questionId: string, answer: string): Promise<boolean> {
    submitting.value[questionId] = true
    try {
      const res = await $api<{ correct: boolean }>(`/v1/lessons/${lessonHashid}/tasks/submit`, {
        method: 'POST',
        body: { task_id: taskId, question_id: questionId, answer }
      })
      if (progress.value) {
        const task = progress.value.tasks.find(t => t.id === taskId)
        const q = task?.questions.find(q => q.id === questionId)
        if (q) {
          q.answered = true
          q.correct = res.correct
          if (res.correct) progress.value.correct_count++
        }
      }
      return res.correct
    } finally {
      submitting.value[questionId] = false
    }
  }

  const completionPercent = computed(() => {
    if (!progress.value || progress.value.total_questions === 0) return 0
    return Math.round((progress.value.correct_count / progress.value.total_questions) * 100)
  })

  const isComplete = computed(() => completionPercent.value === 100)

  return { progress, submitting, answers, loadProgress, submitAnswer, completionPercent, isComplete }
}
