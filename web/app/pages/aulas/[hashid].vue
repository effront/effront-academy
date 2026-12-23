<script setup lang="ts">
import { marked } from 'marked'
import type { GuidedTourStep } from '~/composables/useGuidedTour'

marked.use({ breaks: true })

definePageMeta({ middleware: 'auth' })

type QuestionType = 'text' | 'flag' | 'no_answer'

interface RoomTaskType {
  id: string
  title: string
  questions: Array<{ id: string, text: string, type: QuestionType, hint?: string }>
}

const route = useRoute()
const { $api } = useApi()
const { highlightAllBlocks } = useHighlight()
const { isLoggedIn } = useAuth()

const { sanitize } = useSanitize()
const contentRef = ref<HTMLElement | null>(null)
const hashid = route.params.hashid as string
const pathSlug = route.query.path as string | undefined
const toast = useToast()

interface LessonData {
  hashid: string
  slug: string
  title: string
  access_level: string
  status: string
  duration_minutes: number | null
  xp: number | null
  lab_type: string | null
  content_html: string | null
  front_matter: Record<string, unknown> | null
  learning_path?: { hashid: string, title: string, slug: string } | null
  tasks?: Array<{ id: string, title: string, questions: Array<{ id: string, text: string, type: QuestionType }> }> | null
}

interface SiblingLesson {
  hashid: string
  title: string
  slug: string
}

const needsAuth = ref(false)
const needsEntitlement = ref(false)

const { user } = useAuth()

const lessonUrl = pathSlug ? `/v1/lessons/${hashid}?path=${pathSlug}` : `/v1/lessons/${hashid}`
const { data: lesson, error } = await useAsyncData(`lesson-${hashid}`, () =>
  $api<LessonData>(lessonUrl).catch((e: unknown) => {
    const err = e as Record<string, unknown>
    if (err?.status === 403 || err?.statusCode === 403) {
      if (user.value) {
        needsEntitlement.value = true
      } else {
        needsAuth.value = true
      }
      return null
    }
    throw e
  })
)

if (!needsAuth.value && !needsEntitlement.value && (error.value || !lesson.value)) {
  throw createError({ statusCode: 404, message: 'Aula não encontrada' })
}

const siblings = ref<SiblingLesson[]>([])
const currentIndex = ref(-1)

if (lesson.value?.learning_path) {
  try {
    const pathData = await $api<{ lessons: SiblingLesson[] }>(`/v1/learning_paths/${lesson.value.learning_path.slug}`)
    siblings.value = pathData.lessons || []
    currentIndex.value = siblings.value.findIndex(l => l.hashid === hashid)
  } catch { /* sibling navigation is best-effort */ }
}

const prevLesson = computed(() => currentIndex.value > 0 ? siblings.value[currentIndex.value - 1] : null)
const nextLesson = computed(() => currentIndex.value >= 0 && currentIndex.value < siblings.value.length - 1 ? siblings.value[currentIndex.value + 1] : null)

const pathQuery = pathSlug || lesson.value?.learning_path?.slug
function lessonLink(h: string) {
  return pathQuery ? `/aulas/${h}?path=${pathQuery}` : `/aulas/${h}`
}

const completedSet = ref(new Set<string>())

async function loadProgress() {
  if (!isLoggedIn.value || !lesson.value?.learning_path) return
  try {
    const data = await $api<{ lessons: Array<{ lesson_id: string, status: string }> }>(`/v1/learning_paths/${lesson.value.learning_path.slug}/progress`)
    completedSet.value = new Set((data.lessons || []).filter(l => l.status === 'completed').map(l => l.lesson_id))
  } catch { /* progress loading is best-effort */ }
}

await loadProgress()

// Onboarding guiado (F3): passos do tour vem de front_matter.tutorial
function isTourStep(step: unknown): step is GuidedTourStep {
  if (typeof step !== 'object' || step === null) return false
  const obj = step as { title?: unknown, body?: unknown }
  return typeof obj.title === 'string' && typeof obj.body === 'string'
}

const tutorialSteps = computed<GuidedTourStep[]>(() => {
  const raw = lesson.value?.front_matter?.tutorial
  if (!Array.isArray(raw)) return []
  return raw.filter(isTourStep)
})

// Room mode
const isRoomMode = computed(() => !!lesson.value?.front_matter?.room_mode)
const roomTasks = computed(() => lesson.value?.tasks || [])

const {
  progress: roomProgress,
  submitting: roomSubmitting,
  answers: roomAnswers,
  loadProgress: loadRoomProgress,
  submitAnswer: submitRoomAnswer,
  completionPercent: _roomCompletionPercent,
  isComplete: _roomIsComplete
} = useRoomTasks(hashid)

function getTaskProgress(taskId: string) {
  return roomProgress.value?.tasks.find(t => t.id === taskId)
}

async function handleTaskSubmit(payload: { taskId: string, questionId: string, answer: string }) {
  const correct = await submitRoomAnswer(payload.taskId, payload.questionId, payload.answer)
  if (correct) {
    toast.add({ title: 'Resposta correta', color: 'success' })
  } else {
    toast.add({ title: 'Resposta incorreta - tente novamente', color: 'error' })
  }
}

if (isLoggedIn.value && lesson.value?.front_matter?.room_mode) {
  await loadRoomProgress()
}

function fixMarkdownTables(html: string): string {
  const lines = html.split('\n')
  const result: string[] = []
  let i = 0

  while (i < lines.length) {
    const line = lines[i]!
    const stripped = line.replace(/<\/?p>/g, '').trim()
    if (stripped.startsWith('|') && stripped.endsWith('|')) {
      const tableLines: string[] = []
      while (i < lines.length) {
        const raw = lines[i]!.replace(/<\/?p>/g, '').trim()
        if (!raw.startsWith('|')) break
        tableLines.push(raw)
        i++
      }
      if (tableLines.length >= 2) {
        const md = tableLines.join('\n')
        result.push(marked.parse(md) as string)
      } else {
        result.push(...tableLines.map(l => `<p>${l}</p>`))
      }
    } else {
      result.push(line)
      i++
    }
  }
  return result.join('\n')
}

const renderedContent = computed(() => {
  const raw = lesson.value?.content_html
  if (!raw) return null
  let html = raw.trim().startsWith('<') ? raw : (marked.parse(raw) as string)
  html = html.replace(/^<h1[^>]*>.*?<\/h1>\s*/i, '')
  html = fixMarkdownTables(html)
  html = html.replace(/<a href="(https?:\/\/[^"]+)"/g, '<a href="$1" target="_blank" rel="noopener noreferrer"')
  html = html.replace(/<a ([^>]*)href="(\/[^"]*)"([^>]*)>/g, (_m, before, href, after) => {
    const clean = `${before}${after}`.replace(/\s*target="[^"]*"/g, '').replace(/\s*rel="[^"]*"/g, '').trim()
    return `<a href="${href}" data-internal="true"${clean ? ' ' + clean : ''}>`
  })
  return sanitize(html)
})

const hasLab = computed(() => !!lesson.value?.lab_type)

const accessLabel: Record<string, string> = {
  free: 'Grátis',
  essential: 'Premium',
  complete: 'Max'
}

const accessColor: Record<string, string> = {
  free: 'text-green-400',
  essential: 'text-yellow-400',
  complete: 'text-purple-400'
}

const sidebarOpen = ref(false)
const resourcePanelOpen = ref(false)

const router = useRouter()

function setupContentLinks() {
  nextTick(() => {
    if (!contentRef.value) return
    highlightAllBlocks(contentRef.value)
    contentRef.value.querySelectorAll('a[data-internal]').forEach((el) => {
      el.addEventListener('click', (e) => {
        e.preventDefault()
        const href = (el as HTMLAnchorElement).getAttribute('href')
        if (href) router.push(href)
      })
    })
  })
}

onMounted(setupContentLinks)
watch(renderedContent, setupContentLinks)
</script>

<template>
  <div class="py-10 px-6">
    <!-- Onboarding guiado (F3): so monta no cliente, com aula carregada, logado e tour configurado -->
    <ClientOnly>
      <GuidedTour
        v-if="isLoggedIn && lesson && tutorialSteps.length"
        :lesson-hashid="lesson.hashid"
        :steps="tutorialSteps"
      />
    </ClientOnly>

    <div class="max-w-7xl mx-auto">
      <!-- Breadcrumb -->
      <nav class="flex items-center gap-1.5 text-xs text-white/30 mb-6 flex-wrap">
        <NuxtLink
          to="/trilhas"
          class="hover:text-white/60"
        >Trilhas</NuxtLink>
        <template v-if="lesson?.learning_path">
          <span>/</span>
          <NuxtLink
            :to="`/trilhas/${lesson.learning_path.slug}`"
            class="hover:text-white/60"
          >
            {{ lesson.learning_path.title }}
          </NuxtLink>
        </template>
        <span>/</span>
        <span class="text-white/50">{{ lesson?.title }}</span>
      </nav>

      <div class="flex gap-8">
        <!-- Lesson sidebar (sibling navigation) -->
        <aside
          v-if="siblings.length > 1"
          class="hidden lg:block w-56 shrink-0"
        >
          <div class="sticky top-20">
            <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
              Aulas da trilha ({{ siblings.length }})
            </p>
            <div class="space-y-0.5 max-h-[calc(100vh-8rem)] overflow-y-auto pr-1">
              <NuxtLink
                v-for="(sib, i) in siblings"
                :key="sib.hashid"
                :to="lessonLink(sib.hashid)"
                class="flex items-center gap-2 px-2.5 py-2 rounded-md text-xs transition-colors"
                :class="sib.hashid === hashid
                  ? 'bg-white/8 text-white font-semibold'
                  : 'text-white/40 hover:text-white/70 hover:bg-white/3'"
              >
                <div
                  v-if="isLoggedIn"
                  class="w-4 h-4 rounded-full border shrink-0 flex items-center justify-center"
                  :class="completedSet.has(sib.hashid)
                    ? 'border-green-500 bg-green-500/20'
                    : 'border-[#333]'"
                >
                  <UIcon
                    v-if="completedSet.has(sib.hashid)"
                    name="i-lucide-check"
                    class="w-2.5 h-2.5 text-green-400"
                  />
                </div>
                <span class="text-white/15 tabular-nums w-4 text-right shrink-0">{{ i + 1 }}</span>
                <span class="truncate">{{ sib.title }}</span>
              </NuxtLink>
            </div>
          </div>
        </aside>

        <!-- Mobile sidebar toggle -->
        <button
          v-if="siblings.length > 1"
          class="lg:hidden fixed bottom-4 right-4 z-30 w-10 h-10 rounded-full bg-white/10 border border-[#333] flex items-center justify-center backdrop-blur"
          @click="sidebarOpen = !sidebarOpen"
        >
          <UIcon
            name="i-lucide-list"
            class="w-5 h-5 text-white"
          />
        </button>

        <!-- Mobile sidebar drawer -->
        <Transition name="slide">
          <div
            v-if="sidebarOpen"
            class="lg:hidden fixed inset-0 z-40 flex"
          >
            <div
              class="bg-black/60 flex-1"
              @click="sidebarOpen = false"
            />
            <div class="w-64 bg-black border-l border-white/[0.08] p-4 overflow-y-auto">
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
                Aulas
              </p>
              <NuxtLink
                v-for="(sib, i) in siblings"
                :key="sib.hashid"
                :to="lessonLink(sib.hashid)"
                class="flex items-center gap-2 px-2.5 py-2 rounded-md text-xs transition-colors mb-0.5"
                :class="sib.hashid === hashid
                  ? 'bg-white/8 text-white font-semibold'
                  : 'text-white/40 hover:text-white/70'"
                @click="sidebarOpen = false"
              >
                <span class="text-white/15 tabular-nums w-4 text-right shrink-0">{{ i + 1 }}</span>
                <span class="truncate">{{ sib.title }}</span>
              </NuxtLink>
            </div>
          </div>
        </Transition>

        <!-- Main content -->
        <div class="flex-1 min-w-0">
          <!-- Progress bar -->
          <div
            v-if="siblings.length > 1 && currentIndex >= 0"
            class="mb-6"
          >
            <div class="flex items-center justify-between mb-1">
              <span class="text-[10px] text-white/25 tabular-nums">Aula {{ currentIndex + 1 }} de {{ siblings.length }}</span>
            </div>
            <div class="w-full bg-[#1a1a1a] rounded-full h-1">
              <div
                class="bg-white h-1 rounded-full transition-all"
                :style="{ width: `${((currentIndex + 1) / siblings.length) * 100}%` }"
              />
            </div>
          </div>

          <div class="mb-8">
            <h1 class="text-2xl font-bold tracking-tight text-white">
              {{ lesson?.title }}
            </h1>
            <div class="flex items-center gap-3 mt-3 flex-wrap">
              <span
                v-if="lesson?.access_level"
                class="text-[10.5px] font-bold tracking-widest uppercase"
                :class="accessColor[lesson.access_level] || 'text-white/45'"
              >
                {{ accessLabel[lesson.access_level] || lesson.access_level }}
              </span>
              <span
                v-if="lesson?.duration_minutes"
                class="text-[10.5px] text-white/30"
              >
                {{ lesson.duration_minutes }}min
              </span>
              <span
                v-if="lesson?.xp"
                class="text-[10.5px] text-white/30"
              >
                {{ lesson.xp }}xp
              </span>
              <span
                v-if="hasLab"
                class="text-[10.5px] font-bold tracking-widest uppercase text-emerald-400"
              >
                Lab incluso
              </span>
            </div>
          </div>

          <USeparator class="mb-8" />

          <!-- Room mode: Machine info card -->
          <MachineInfoCard
            v-if="isRoomMode && isLoggedIn && lesson?.lab_type"
            :lesson-hashid="hashid"
            :lab-type="lesson.lab_type"
            class="mb-6"
          />

          <!-- Room mode: Progress bar -->
          <RoomProgress
            v-if="isRoomMode && roomProgress && roomProgress.tasks.length > 0"
            :tasks="roomProgress.tasks"
            :total-questions="roomProgress.total_questions"
            :correct-count="roomProgress.correct_count"
            class="mb-8"
          />

          <!-- nosemgrep: javascript.vue.security.vue-v-html.vue-v-html -->
          <ClientOnly v-if="renderedContent">
            <article
              ref="contentRef"
              class="lesson-content"
              v-html="renderedContent"
            />
          </ClientOnly>

          <div
            v-else-if="needsEntitlement"
            class="border border-dashed border-white/[0.08] rounded-md p-12 text-center"
          >
            <p class="text-lg font-bold text-white mb-2">
              Conteúdo exclusivo
            </p>
            <p class="text-sm text-white/42 mb-6">
              Esta aula faz parte de um plano pago. Atualize seu plano para acessar.
            </p>
            <UButton
              to="/conta?tab=subscription"
              label="Ver planos"
              color="neutral"
              variant="solid"
              size="md"
            />
          </div>

          <div
            v-else-if="needsAuth"
            class="border border-dashed border-white/[0.08] rounded-md p-12 text-center"
          >
            <p class="text-lg font-bold text-white mb-2">
              Conteúdo exclusivo
            </p>
            <p class="text-sm text-white/42 mb-6">
              Faça login para acessar esta aula.
            </p>
            <UButton
              :to="`/login?redirect=/aulas/${hashid}`"
              label="Entrar"
              color="neutral"
              variant="solid"
              size="md"
            />
          </div>

          <div
            v-else
            class="border border-dashed border-white/[0.08] rounded-md p-8 text-center"
          >
            <p class="text-sm text-white/42">
              Conteúdo desta aula será adicionado em breve.
            </p>
          </div>

          <!-- Room mode: Task panels -->
          <div
            v-if="isRoomMode && roomTasks.length > 0"
            class="mt-10 space-y-6"
          >
            <RoomTaskPanel
              v-for="(task, i) in roomTasks"
              :key="task.id"
              v-model:answers="roomAnswers"
              :task="(task as RoomTaskType)"
              :task-index="i"
              :task-progress="getTaskProgress(task.id)"
              :submitting="roomSubmitting"
              @submit="handleTaskSubmit"
            />
          </div>

          <LessonProgress
            v-if="lesson?.hashid && (!isRoomMode || !roomTasks.length)"
            :hashid="lesson.hashid"
            @completed="loadProgress"
          />

          <!-- Prev / Next navigation -->
          <div
            v-if="prevLesson || nextLesson"
            class="mt-10 pt-6 border-t border-white/[0.08] flex items-stretch gap-3"
          >
            <NuxtLink
              v-if="prevLesson"
              :to="lessonLink(prevLesson.hashid)"
              class="flex-1 p-4 bg-white/[0.03] border border-white/[0.08] rounded-md hover:border-white/[0.14] transition-colors"
            >
              <p class="text-[10px] text-white/25 uppercase tracking-wider mb-1">Anterior</p>
              <p class="text-sm font-bold text-white truncate">{{ prevLesson.title }}</p>
            </NuxtLink>
            <div
              v-else
              class="flex-1"
            />
            <NuxtLink
              v-if="nextLesson"
              :to="lessonLink(nextLesson.hashid)"
              class="flex-1 p-4 bg-white/[0.03] border border-white/[0.08] rounded-md hover:border-white/[0.14] transition-colors text-right"
            >
              <p class="text-[10px] text-white/25 uppercase tracking-wider mb-1">Próxima</p>
              <p class="text-sm font-bold text-white truncate">{{ nextLesson.title }}</p>
            </NuxtLink>
          </div>
        </div>

        <!-- Resource panel + Notepad (right sidebar, desktop) -->
        <aside
          v-if="isLoggedIn && lesson"
          class="hidden xl:block w-72 shrink-0"
        >
          <div class="sticky top-20 space-y-3 max-h-[calc(100vh-6rem)] overflow-y-auto pr-0.5">
            <ResourcePanel
              :lesson-hashid="lesson.hashid"
              :lab-type="lesson.lab_type"
              :front-matter="lesson.front_matter"
              :has-lab="hasLab"
            />
            <LessonNotepad :lesson-hashid="lesson.hashid" />
          </div>
        </aside>
      </div>

      <!-- Resource panel mobile toggle -->
      <button
        v-if="isLoggedIn && lesson"
        class="xl:hidden fixed bottom-4 z-30 w-10 h-10 rounded-full bg-white/10 border border-[#333] flex items-center justify-center backdrop-blur"
        :class="siblings.length > 1 ? 'right-16' : 'right-4'"
        @click="resourcePanelOpen = !resourcePanelOpen"
      >
        <UIcon
          name="i-lucide-panel-right"
          class="w-5 h-5 text-white"
        />
      </button>

      <!-- Resource panel mobile drawer -->
      <Transition name="slide-right">
        <div
          v-if="resourcePanelOpen"
          class="xl:hidden fixed inset-0 z-40 flex"
        >
          <div
            class="bg-black/60 flex-1"
            @click="resourcePanelOpen = false"
          />
          <div class="w-80 max-w-[85vw] bg-black border-l border-white/[0.08] p-4 overflow-y-auto space-y-3">
            <ResourcePanel
              v-if="lesson"
              :lesson-hashid="lesson.hashid"
              :lab-type="lesson.lab_type"
              :front-matter="lesson.front_matter"
              :has-lab="hasLab"
            />
            <LessonNotepad
              v-if="lesson"
              :lesson-hashid="lesson.hashid"
            />
          </div>
        </div>
      </Transition>
    </div>
  </div>
</template>

<style scoped>
.slide-enter-active,
.slide-leave-active {
  transition: transform 0.2s ease;
}
.slide-enter-from,
.slide-leave-to {
  transform: translateX(100%);
}

.slide-right-enter-active,
.slide-right-leave-active {
  transition: transform 0.2s ease;
}
.slide-right-enter-from,
.slide-right-leave-to {
  transform: translateX(100%);
}

.lesson-content {
  color: #d4d4d8;
  font-size: 0.9375rem;
  line-height: 1.8;
}

.lesson-content :deep(h1) {
  font-size: 1.75rem;
  font-weight: 700;
  color: #ffffff;
  letter-spacing: -0.025em;
  margin-top: 2.5rem;
  margin-bottom: 1rem;
}

.lesson-content :deep(h2) {
  font-size: 1.375rem;
  font-weight: 700;
  color: #ffffff;
  letter-spacing: -0.02em;
  margin-top: 2.5rem;
  margin-bottom: 0.75rem;
  padding-bottom: 0.5rem;
  border-bottom: 1px solid #1a1a1a;
}

.lesson-content :deep(h2:has(+ p):where(:is([id*="lab"], [id*="Laborat"]))) {
  border-left: 3px solid #10b981;
  padding-left: 0.75rem;
  border-bottom-color: #10b981;
}

.lesson-content :deep(h3) {
  font-size: 1.125rem;
  font-weight: 700;
  color: #e4e4e7;
  margin-top: 1.5rem;
  margin-bottom: 0.5rem;
}

.lesson-content :deep(h4) {
  font-size: 1rem;
  font-weight: 600;
  color: #e4e4e7;
  margin-top: 1.25rem;
  margin-bottom: 0.5rem;
}

.lesson-content :deep(p) {
  margin-bottom: 1rem;
}

.lesson-content :deep(a) {
  color: #60a5fa;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.lesson-content :deep(a:hover) {
  color: #93bbfd;
}

.lesson-content :deep(a[href*="portswigger"]),
.lesson-content :deep(a[href*="tryhackme"]),
.lesson-content :deep(a[href*="hackthebox"]) {
  color: #34d399;
  font-weight: 600;
}

.lesson-content :deep(strong) {
  color: #ffffff;
  font-weight: 600;
}

.lesson-content :deep(ul),
.lesson-content :deep(ol) {
  margin-bottom: 1rem;
  padding-left: 1.5rem;
}

.lesson-content :deep(ul) {
  list-style-type: disc;
}

.lesson-content :deep(ol) {
  list-style-type: decimal;
}

.lesson-content :deep(li) {
  margin-bottom: 0.375rem;
}

.lesson-content :deep(li > ul),
.lesson-content :deep(li > ol) {
  margin-top: 0.375rem;
  margin-bottom: 0;
}

.lesson-content :deep(blockquote) {
  border-left: 3px solid #3f3f46;
  padding: 0.75rem 1rem;
  margin: 1rem 0;
  background: #0a0a0a;
  border-radius: 0 6px 6px 0;
  color: #a1a1aa;
}

.lesson-content :deep(blockquote p) {
  margin-bottom: 0;
}

.lesson-content :deep(pre) {
  background: #0a0a0a;
  border: 1px solid #1a1a1a;
  border-radius: 6px;
  padding: 1rem;
  overflow-x: auto;
  margin: 1rem 0;
  font-size: 0.8125rem;
  line-height: 1.6;
  position: relative;
}

.lesson-content :deep(code) {
  font-family: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', monospace;
  font-size: 0.85em;
}

.lesson-content :deep(:not(pre) > code) {
  background: #18181b;
  border: 1px solid #27272a;
  border-radius: 4px;
  padding: 0.125rem 0.375rem;
  color: #e4e4e7;
}

.lesson-content :deep(.code-block-wrapper) {
  position: relative;
  margin: 1rem 0;
}

.lesson-content :deep(.code-block-wrapper pre) {
  margin: 0;
  background: #0a0a0a !important;
  border: 1px solid #1a1a1a;
  border-radius: 6px;
  padding: 1rem;
  overflow-x: auto;
  font-size: 0.8125rem;
  line-height: 1.6;
}

.lesson-content :deep(.code-block-wrapper pre code) {
  font-family: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', monospace;
  font-size: 0.8125rem;
  background: none;
  border: none;
  padding: 0;
}

.lesson-content :deep(.code-block-wrapper .shiki span) {
  font-family: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', monospace;
}

.lesson-content :deep(.code-copy-btn) {
  position: absolute;
  top: 0.5rem;
  right: 0.5rem;
  z-index: 10;
  padding: 0.25rem 0.625rem;
  font-size: 0.6875rem;
  font-weight: 600;
  letter-spacing: 0.04em;
  color: #71717a;
  background: #18181b;
  border: 1px solid #27272a;
  border-radius: 4px;
  cursor: pointer;
  transition: color 0.15s, border-color 0.15s;
  font-family: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', monospace;
}

.lesson-content :deep(.code-copy-btn:hover) {
  color: #e4e4e7;
  border-color: #3f3f46;
}

.lesson-content :deep(.code-lang-label) {
  position: absolute;
  top: 0.5rem;
  left: 0.75rem;
  z-index: 10;
  font-size: 0.625rem;
  font-weight: 700;
  letter-spacing: 0.1em;
  text-transform: uppercase;
  color: #52525b;
  font-family: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', monospace;
  pointer-events: none;
}

.lesson-content :deep(table) {
  width: 100%;
  border-collapse: collapse;
  margin: 1rem 0;
  font-size: 0.875rem;
}

.lesson-content :deep(th) {
  text-align: left;
  font-weight: 600;
  color: #ffffff;
  padding: 0.625rem 0.75rem;
  border-bottom: 2px solid #27272a;
  background: #0a0a0a;
}

.lesson-content :deep(td) {
  padding: 0.5rem 0.75rem;
  border-bottom: 1px solid #1a1a1a;
}

.lesson-content :deep(tr:hover td) {
  background: #0a0a0a;
}

.lesson-content :deep(hr) {
  border: none;
  border-top: 1px solid #1a1a1a;
  margin: 2rem 0;
}

.lesson-content :deep(img) {
  max-width: 100%;
  border-radius: 6px;
  margin: 1rem 0;
}
</style>
