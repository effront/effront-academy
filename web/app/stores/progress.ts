import { defineStore } from 'pinia'

interface LessonProgressItem {
  lesson_id: string
  status: 'not_started' | 'in_progress' | 'completed'
  completed_at: string | null
}

interface PathProgress {
  total: number
  completed: number
  in_progress: number
  percentage: number
  completed_path: boolean
}

interface OverallStats {
  lessonsCompleted: number
  quizzesPassed: number
  totalXp: number
}

export const useProgressStore = defineStore('progress', () => {
  const { $api } = useApi()

  const lessonProgress = ref<Record<string, LessonProgressItem>>({})
  const pathProgress = ref<Record<string, PathProgress>>({})
  const completedLessons = ref<Set<string>>(new Set())
  const enrolledPaths = ref<Array<{ hashid: string, slug: string, title: string, status: string }>>([])
  const overallStats = ref<OverallStats>({ lessonsCompleted: 0, quizzesPassed: 0, totalXp: 0 })
  const totalXp = ref(0)
  const loading = ref(false)

  async function fetchProgress() {
    try {
      loading.value = true
      const data = await $api<{ lessons: LessonProgressItem[], total_xp: number }>('/v1/progress')
      totalXp.value = data.total_xp || 0
      overallStats.value.totalXp = data.total_xp || 0
      const map: Record<string, LessonProgressItem> = {}
      const completed = new Set<string>()
      for (const item of (data.lessons || [])) {
        map[item.lesson_id] = item
        if (item.status === 'completed') {
          completed.add(item.lesson_id)
        }
      }
      lessonProgress.value = map
      completedLessons.value = completed
      overallStats.value.lessonsCompleted = completed.size
    } catch {
      // silent
    } finally {
      loading.value = false
    }
  }

  async function fetchEnrolledPaths() {
    try {
      const data = await $api<Array<{ hashid: string, status: string, learning_path: { hashid: string, title: string, slug: string } }>>('/v1/enrollments')
      enrolledPaths.value = (data || []).map(e => ({
        hashid: e.learning_path.hashid,
        slug: e.learning_path.slug,
        title: e.learning_path.title,
        status: e.status
      }))
    } catch {
      // silent
    }
  }

  async function fetchQuizStats() {
    try {
      const data = await $api<Array<{ id: string, event_type: string, points: number }>>('/v1/xp_events')
      overallStats.value.quizzesPassed = (data || []).filter(e => e.event_type === 'quiz_pass').length
    } catch {
      // silent
    }
  }

  async function fetchAll() {
    await Promise.all([fetchProgress(), fetchEnrolledPaths(), fetchQuizStats()])
  }

  async function completeLesson(hashid: string) {
    const data = await $api<{ status: string, xp_earned: number }>(`/v1/lessons/${hashid}/complete`, {
      method: 'POST'
    })
    totalXp.value += data.xp_earned || 0
    overallStats.value.totalXp += data.xp_earned || 0
    completedLessons.value.add(hashid)
    overallStats.value.lessonsCompleted = completedLessons.value.size
    return data
  }

  async function markLessonComplete(hashid: string) {
    return completeLesson(hashid)
  }

  function isLessonCompleted(lessonId: string) {
    return lessonProgress.value[lessonId]?.status === 'completed' || completedLessons.value.has(lessonId)
  }

  return {
    lessonProgress,
    pathProgress,
    completedLessons,
    enrolledPaths,
    overallStats,
    totalXp,
    loading,
    fetchProgress,
    fetchEnrolledPaths,
    fetchQuizStats,
    fetchAll,
    completeLesson,
    markLessonComplete,
    isLessonCompleted
  }
})
