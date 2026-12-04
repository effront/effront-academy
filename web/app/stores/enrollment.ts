import { defineStore } from 'pinia'

interface LearningPath {
  hashid: string
  title: string
  slug: string
}

interface Enrollment {
  hashid: string
  status: string
  learning_path: LearningPath
  created_at: string
}

export const useEnrollmentStore = defineStore('enrollment', () => {
  const { $api } = useApi()

  const enrollments = ref<Enrollment[]>([])
  const loading = ref(false)

  async function fetchEnrollments() {
    try {
      loading.value = true
      const data = await $api<Enrollment[]>('/v1/enrollments')
      enrollments.value = data || []
    } catch {
      enrollments.value = []
    } finally {
      loading.value = false
    }
  }

  async function enroll(pathSlug: string) {
    const data = await $api<Enrollment>(`/v1/learning_paths/${pathSlug}/enroll`, {
      method: 'POST'
    })
    enrollments.value.push(data)
    return data
  }

  function isEnrolled(pathSlug: string) {
    return enrollments.value.some(e => e.learning_path.slug === pathSlug)
  }

  return { enrollments, loading, fetchEnrollments, enroll, isEnrolled }
})
