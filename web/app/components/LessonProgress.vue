<script setup lang="ts">
const props = defineProps<{ hashid: string }>()
const emit = defineEmits<{ completed: [] }>()
const { $api } = useApi()
const { isLoggedIn, fetchUser } = useAuth()
const toast = useToast()

const completed = ref(false)
const loading = ref(false)
const xpEarned = ref(0)

async function checkProgress() {
  if (!isLoggedIn.value) return
  try {
    const res = await $api<{ lessons: Array<{ lesson: { hashid: string }, status: string }> }>('/v1/progress')
    const progresses = res?.lessons
    if (Array.isArray(progresses)) {
      completed.value = progresses.some(p => p.lesson?.hashid === props.hashid && p.status === 'completed')
    }
  } catch {
    // not started
  }
}

async function markComplete() {
  loading.value = true
  try {
    const res = await $api<{ status: string, xp_earned: number }>(`/v1/lessons/${props.hashid}/complete`, {
      method: 'POST'
    })
    completed.value = true
    emit('completed')
    xpEarned.value = res.xp_earned || 25
    toast.add({ title: `Aula concluída! +${xpEarned.value}xp`, color: 'success' })
    fetchUser()
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, string>>
    toast.add({ title: err?.data?.error || 'Erro ao marcar como concluída', color: 'error' })
  } finally {
    loading.value = false
  }
}

onMounted(checkProgress)
</script>

<template>
  <div
    v-if="isLoggedIn"
    class="mt-8 pt-8 border-t border-white/[0.08] flex items-center justify-between"
  >
    <div
      v-if="completed"
      class="flex items-center gap-3"
    >
      <span class="text-green-400 text-lg">&#10003;</span>
      <span class="text-sm font-bold text-green-400">Aula concluída</span>
      <span
        v-if="xpEarned"
        class="text-sm font-bold text-green-400/60"
      >+{{ xpEarned }}xp</span>
    </div>
    <div
      v-else
      class="flex items-center justify-between w-full"
    >
      <p class="text-sm text-white/42">
        Terminou esta aula?
      </p>
      <UButton
        label="Marcar como concluída"
        color="neutral"
        variant="outline"
        size="sm"
        :loading="loading"
        @click="markComplete"
      />
    </div>
  </div>
</template>
