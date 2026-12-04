import { defineStore } from 'pinia'

interface XpEvent {
  id: string
  event_type: string
  points: number
  source_type: string | null
  source_id: string | null
  created_at: string
}

export const useXpStore = defineStore('xp', () => {
  const { $api } = useApi()

  const events = ref<XpEvent[]>([])
  const loading = ref(false)

  async function fetchEvents() {
    try {
      loading.value = true
      const data = await $api<XpEvent[]>('/v1/xp_events')
      events.value = data
    } catch {
      // silent
    } finally {
      loading.value = false
    }
  }

  const totalXp = computed(() => events.value.reduce((sum, e) => sum + e.points, 0))

  return { events, loading, fetchEvents, totalXp }
})
