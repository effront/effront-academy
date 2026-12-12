<script setup lang="ts">
const props = defineProps<{ hashid: string }>()
const emit = defineEmits<{ completed: [] }>()
const { $api } = useApi()
const { isLoggedIn, fetchUser } = useAuth()
const toast = useToast()

const completed = ref(false)
const loading = ref(false)
const xpEarned = ref(0)
const pathCompleted = ref<{ slug: string, title: string } | null>(null)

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
    const res = await $api<{ status: string, xp_earned: number, path_completed?: { slug: string, title: string } }>(`/v1/lessons/${props.hashid}/complete`, {
      method: 'POST'
    })
    completed.value = true
    emit('completed')
    xpEarned.value = res.xp_earned || 25
    if (res.path_completed) {
      pathCompleted.value = res.path_completed
    } else {
      toast.add({ title: `Aula concluída! +${xpEarned.value}xp`, color: 'success' })
    }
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
    class="mt-8 pt-8 border-t border-white/[0.08]"
  >
    <!-- Path completed celebration -->
    <div
      v-if="pathCompleted"
      class="relative overflow-hidden rounded-xl border border-green-500/20 bg-green-500/[0.04] p-8 text-center mb-6"
    >
      <div
        class="absolute inset-0 pointer-events-none"
        style="background: radial-gradient(circle 300px at 50% 30%, rgba(34,197,94,0.08) 0%, transparent 70%);"
      />
      <div class="relative">
        <div class="flex justify-center mb-4">
          <div class="w-16 h-16 rounded-full bg-green-500/10 border border-green-500/20 flex items-center justify-center">
            <UIcon
              name="i-lucide-trophy"
              class="w-8 h-8 text-green-400"
            />
          </div>
        </div>
        <p class="text-[10px] font-bold tracking-widest uppercase text-green-400/60 mb-2">
          Trilha concluída
        </p>
        <h3 class="text-xl font-bold text-white mb-2">
          Parabéns! Você completou {{ pathCompleted.title }}
        </h3>
        <p class="text-sm text-white/40 mb-6">
          Seu certificado de conclusão foi gerado automaticamente.
        </p>
        <div class="flex items-center justify-center gap-3">
          <NuxtLink
            to="/certificados"
            class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-sm transition-colors hover:bg-white/90"
          >
            <UIcon
              name="i-lucide-award"
              class="w-4 h-4"
            />
            Ver certificado
          </NuxtLink>
          <NuxtLink
            :to="`/trilhas/${pathCompleted.slug}`"
            class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg border border-white/[0.1] text-white/60 font-bold text-sm transition-colors hover:text-white hover:border-white/[0.2]"
          >
            Ver trilha
          </NuxtLink>
        </div>
      </div>
    </div>

    <!-- Normal completion state -->
    <div
      v-else-if="completed"
      class="flex items-center gap-3"
    >
      <span class="text-green-400 text-lg">&#10003;</span>
      <span class="text-sm font-bold text-green-400">Aula concluída</span>
      <span
        v-if="xpEarned"
        class="text-sm font-bold text-green-400/60"
      >+{{ xpEarned }}xp</span>
    </div>

    <!-- Not completed -->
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
