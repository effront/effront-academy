<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { $api } = useApi()

interface LearningPath {
  hashid: string
  title: string
  slug: string
}

interface Enrollment {
  hashid: string
  status: string
  learning_path: LearningPath
}

interface ProgressSummary {
  total: number
  completed: number
  percentage: number
}

interface CompletedLesson {
  lesson_id: string
  lesson_title: string
  completed_at: string
}

interface PathWithProgress {
  enrollment: Enrollment
  progress: ProgressSummary
  completedLessons: CompletedLesson[]
}

const loading = ref(true)
const paths = ref<PathWithProgress[]>([])

const { data: xpEvents } = useAsyncData('progress-xp', () =>
  $api<Array<{ id: string, event_type: string, points: number }>>('/v1/xp_events').catch(() => []),
{ default: () => [], server: false }
)

const totalLessonsCompleted = computed(() => {
  let count = 0
  for (const p of paths.value) {
    count += p.progress.completed
  }
  return count
})

const quizzesPassed = computed(() =>
  (xpEvents.value || []).filter(e => e.event_type === 'quiz_pass').length
)

const totalXp = computed(() =>
  (xpEvents.value || []).reduce((sum, e) => sum + e.points, 0)
)

async function loadProgress() {
  try {
    loading.value = true
    const enrollments = await $api<Enrollment[]>('/v1/enrollments')

    const result: PathWithProgress[] = []
    for (const enrollment of (enrollments || [])) {
      try {
        const data = await $api<{
          total: number
          completed: number
          percentage: number
          lessons: Array<{ lesson_id: string, lesson_title: string, status: string, completed_at: string | null }>
        }>(`/v1/learning_paths/${enrollment.learning_path.slug}/progress`)

        result.push({
          enrollment,
          progress: {
            total: data.total || 0,
            completed: data.completed || 0,
            percentage: data.percentage || 0
          },
          completedLessons: (data.lessons || [])
            .filter(l => l.status === 'completed' && l.completed_at)
            .map(l => ({
              lesson_id: l.lesson_id,
              lesson_title: l.lesson_title,
              completed_at: l.completed_at!
            }))
            .sort((a, b) => new Date(b.completed_at).getTime() - new Date(a.completed_at).getTime())
        })
      } catch {
        result.push({
          enrollment,
          progress: { total: 0, completed: 0, percentage: 0 },
          completedLessons: []
        })
      }
    }

    paths.value = result
  } catch {
    paths.value = []
  } finally {
    loading.value = false
  }
}

await loadProgress()

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR')
}
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-4xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Meu progresso
      </h1>
      <p class="text-sm text-neutral-500 mb-8">
        Acompanhe o andamento das trilhas em que você está matriculado.
      </p>

      <!-- Stats cards -->
      <div class="grid grid-cols-3 gap-4 mb-8">
        <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md">
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-2">
            Aulas concluídas
          </p>
          <p class="text-2xl font-extrabold text-white tabular-nums">
            {{ totalLessonsCompleted }}
          </p>
        </div>
        <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md">
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-2">
            Quizzes aprovados
          </p>
          <p class="text-2xl font-extrabold text-white tabular-nums">
            {{ quizzesPassed }}
          </p>
        </div>
        <div class="p-5 bg-white/[0.03] border border-white/[0.08] rounded-md">
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-2">
            XP total
          </p>
          <p class="text-2xl font-extrabold text-white tabular-nums">
            {{ totalXp }}
          </p>
        </div>
      </div>

      <USeparator class="mb-8" />

      <p class="text-xs font-bold tracking-[0.18em] uppercase text-white/42 mb-6">
        Progresso por trilha
      </p>

      <div
        v-if="loading"
        class="text-sm text-white/42"
      >
        Carregando...
      </div>

      <div
        v-else-if="paths.length"
        class="flex flex-col gap-6"
      >
        <div
          v-for="item in paths"
          :key="item.enrollment.hashid"
          class="bg-white/[0.03] border border-white/[0.08] rounded-md p-6"
        >
          <div class="flex items-center justify-between mb-4">
            <NuxtLink
              :to="`/trilhas/${item.enrollment.learning_path.slug}`"
              class="text-lg font-bold tracking-tight text-white hover:text-white/80"
            >
              {{ item.enrollment.learning_path.title }}
            </NuxtLink>
            <span class="text-xs text-white/42 tabular-nums">
              {{ item.progress.completed }}/{{ item.progress.total }} aulas
            </span>
          </div>

          <div class="w-full bg-[#1a1a1a] rounded-full h-2 mb-2">
            <div
              class="bg-white h-2 rounded-full transition-all duration-300"
              :style="{ width: `${item.progress.percentage}%` }"
            />
          </div>
          <p class="text-xs text-white/42 tabular-nums mb-4">
            {{ item.progress.percentage }}% concluído
          </p>

          <div v-if="item.completedLessons.length">
            <p class="text-xs font-bold tracking-[0.18em] uppercase text-white/42 mb-3">
              Aulas concluídas
            </p>
            <div class="flex flex-col gap-2">
              <div
                v-for="lesson in item.completedLessons"
                :key="lesson.lesson_id"
                class="flex items-center justify-between text-sm border-b border-white/[0.08] pb-2 last:border-0 last:pb-0"
              >
                <span class="text-neutral-300">{{ lesson.lesson_title }}</span>
                <span class="text-xs text-neutral-500 tabular-nums">{{ formatDate(lesson.completed_at) }}</span>
              </div>
            </div>
          </div>

          <p
            v-else
            class="text-sm text-white/30"
          >
            Nenhuma aula concluída nesta trilha.
          </p>
        </div>
      </div>

      <div
        v-else
        class="border border-dashed border-white/[0.08] rounded-md p-8 text-center"
      >
        <p class="text-sm text-white/42 mb-4">
          Você ainda não está matriculado em nenhuma trilha.
        </p>
        <UButton
          to="/trilhas"
          label="Ver trilhas disponíveis"
          color="neutral"
          variant="outline"
          size="sm"
        />
      </div>
    </div>
  </div>
</template>
