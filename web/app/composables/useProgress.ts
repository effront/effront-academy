interface LessonProgressEntry {
  id: string
  status: 'not_started' | 'in_progress' | 'completed'
  lesson: {
    hashid: string
    title: string
    slug: string
  }
  created_at: string
  updated_at: string
}

interface ProgressData {
  lessons: LessonProgressEntry[]
  total_xp: number
}

export function useProgress() {
  const { $api } = useApi()
  const progress = useState<ProgressData | null>('progress:data', () => null)
  const loading = useState('progress:loading', () => false)

  async function fetchProgress() {
    try {
      loading.value = true
      progress.value = await $api<ProgressData>('/v1/progress')
    } catch {
      progress.value = null
    } finally {
      loading.value = false
    }
  }

  async function markComplete(lessonHashid: string) {
    await $api('/v1/progress', {
      method: 'PUT',
      body: { lesson_hashid: lessonHashid, status: 'completed' }
    })
    await fetchProgress()
  }

  function isCompleted(lessonHashid: string): boolean {
    return progress.value?.lessons?.some(
      p => p.lesson.hashid === lessonHashid && p.status === 'completed'
    ) ?? false
  }

  function completedCount(lessonHashids: string[]): number {
    if (!progress.value?.lessons) return 0
    return lessonHashids.filter(h => isCompleted(h)).length
  }

  return { progress, loading, fetchProgress, markComplete, isCompleted, completedCount }
}
