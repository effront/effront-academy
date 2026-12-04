<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()
const { sanitize } = useSanitize()

interface AdminLesson {
  hashid: string
  slug: string
  title: string
  status: string
  access_level: string
  duration_minutes: number | null
  xp: number | null
  lab_type: string | null
}

interface AdminModule {
  hashid: string
  slug: string
  title: string
  position: number
}

interface LessonDetail extends AdminLesson {
  content_html: string | null
  front_matter: Record<string, unknown> | null
}

const { data: lessons, refresh } = await useAsyncData('admin-aulas', () =>
  $api<AdminLesson[]>('/v1/admin/lessons')
)

const { data: modules } = await useAsyncData('admin-modules-list', () =>
  $api<AdminModule[]>('/v1/admin/course_modules')
)

const statusColor: Record<string, string> = {
  published: 'text-green-400',
  draft: 'text-yellow-400',
  archived: 'text-neutral-500'
}

const accessColor: Record<string, string> = {
  free: 'text-green-400',
  essential: 'text-yellow-400',
  complete: 'text-purple-400'
}

// Modal state
const showForm = ref(false)
const editing = ref<AdminLesson | null>(null)
const saving = ref(false)
const confirmDelete = ref<AdminLesson | null>(null)
const deleting = ref(false)
const viewingContent = ref<LessonDetail | null>(null)
const loadingContent = ref(false)

// Form fields
const form = reactive({
  title: '',
  slug: '',
  course_module_id: '',
  position: 1,
  status: 'draft',
  access_level: 'free',
  duration_minutes: null as number | null,
  xp: null as number | null,
  lab_type: '',
  room_mode: false,
  tasksJson: ''
})

const tasksJsonError = ref('')

const TASKS_TEMPLATE = JSON.stringify([
  {
    id: 'task-1',
    title: 'Nome da Task',
    questions: [
      {
        id: 'q1',
        text: 'Pergunta aqui',
        type: 'text',
        answer_hash: ''
      },
      {
        id: 'q2',
        text: 'Instrucao sem resposta',
        type: 'no_answer',
        answer_hash: null
      }
    ]
  }
], null, 2)

function openCreate() {
  editing.value = null
  form.title = ''
  form.slug = ''
  form.course_module_id = modules.value?.[0]?.hashid || ''
  form.position = 1
  form.status = 'draft'
  form.access_level = 'free'
  form.duration_minutes = null
  form.xp = null
  form.lab_type = ''
  form.room_mode = false
  form.tasksJson = ''
  tasksJsonError.value = ''
  showForm.value = true
}

async function openEdit(l: AdminLesson) {
  editing.value = l
  form.title = l.title
  form.slug = l.slug
  form.status = l.status
  form.access_level = l.access_level
  form.duration_minutes = l.duration_minutes
  form.xp = l.xp
  form.lab_type = l.lab_type || ''
  form.room_mode = false
  form.tasksJson = ''
  tasksJsonError.value = ''
  showForm.value = true

  // Fetch lesson detail to get front_matter
  try {
    const detail = await $api<LessonDetail>(`/v1/admin/lessons/${l.hashid}`)
    if (detail.front_matter) {
      form.room_mode = detail.front_matter.room_mode === true
      if (detail.front_matter.tasks) {
        form.tasksJson = JSON.stringify(detail.front_matter.tasks, null, 2)
      }
    }
  } catch {
    // Lesson may not have a version yet
  }
}

async function viewContent(l: AdminLesson) {
  loadingContent.value = true
  try {
    const detail = await $api<LessonDetail>(`/v1/admin/lessons/${l.hashid}`)
    viewingContent.value = detail
  } finally {
    loadingContent.value = false
  }
}

function validateTasksJson(): boolean {
  tasksJsonError.value = ''
  if (!form.room_mode || !form.tasksJson.trim()) return true
  try {
    const parsed = JSON.parse(form.tasksJson)
    if (!Array.isArray(parsed)) {
      tasksJsonError.value = 'Tasks deve ser um array JSON.'
      return false
    }
    for (const task of parsed) {
      if (!task.id || !task.title) {
        tasksJsonError.value = 'Cada task precisa de id e title.'
        return false
      }
      if (!Array.isArray(task.questions)) {
        tasksJsonError.value = `Task "${task.id}" precisa de um array questions.`
        return false
      }
      for (const q of task.questions) {
        if (!q.id || !q.text || !q.type) {
          tasksJsonError.value = `Question em "${task.id}" precisa de id, text e type.`
          return false
        }
      }
    }
    return true
  } catch (e) {
    tasksJsonError.value = `JSON invalido: ${(e as Error).message}`
    return false
  }
}

async function save() {
  saving.value = true
  try {
    if (!validateTasksJson()) {
      saving.value = false
      return
    }

    const body: Record<string, unknown> = {
      lesson: {
        title: form.title,
        slug: form.slug,
        status: form.status,
        access_level: form.access_level,
        duration_minutes: form.duration_minutes,
        xp: form.xp,
        lab_type: form.lab_type || null
      }
    }
    if (!editing.value) {
      ;(body.lesson as Record<string, unknown>).course_module_id = form.course_module_id
      ;(body.lesson as Record<string, unknown>).position = form.position
    }

    // Include front_matter for room_mode when editing
    if (editing.value) {
      const frontMatter: Record<string, unknown> = {
        room_mode: form.room_mode
      }
      if (form.room_mode && form.tasksJson.trim()) {
        frontMatter.tasks = JSON.parse(form.tasksJson)
      } else if (!form.room_mode) {
        frontMatter.tasks = null
      }
      body.front_matter = frontMatter
    }

    if (editing.value) {
      await $api(`/v1/admin/lessons/${editing.value.hashid}`, {
        method: 'PATCH',
        body
      })
    } else {
      await $api('/v1/admin/lessons', {
        method: 'POST',
        body
      })
    }
    showForm.value = false
    await refresh()
  } finally {
    saving.value = false
  }
}

async function doDelete() {
  if (!confirmDelete.value) return
  deleting.value = true
  try {
    await $api(`/v1/admin/lessons/${confirmDelete.value.hashid}`, {
      method: 'DELETE'
    })
    confirmDelete.value = null
    await refresh()
  } finally {
    deleting.value = false
  }
}
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Aulas
      </h1>

      <nav class="flex gap-4 text-xs font-bold tracking-widest uppercase text-white/42 mb-8">
        <NuxtLink
          to="/admin"
          class="hover:text-white/60"
        >Dashboard</NuxtLink>
        <NuxtLink
          to="/admin/users"
          class="hover:text-white/60"
        >Users</NuxtLink>
        <NuxtLink
          to="/admin/trilhas"
          class="hover:text-white/60"
        >Trilhas</NuxtLink>
        <NuxtLink
          to="/admin/modulos"
          class="hover:text-white/60"
        >Módulos</NuxtLink>
        <NuxtLink
          to="/admin/aulas"
          class="text-white"
        >Aulas</NuxtLink>
        <NuxtLink
          to="/admin/imports"
          class="hover:text-white/60"
        >Imports</NuxtLink>
        <NuxtLink
          to="/admin/entitlements"
          class="hover:text-white/60"
        >Entitlements</NuxtLink>
        <NuxtLink
          to="/admin/lab-templates"
          class="hover:text-white/60"
        >Lab Templates</NuxtLink>
        <NuxtLink
          to="/admin/lab-sessions"
          class="hover:text-white/60"
        >Lab Sessions</NuxtLink>
      </nav>

      <USeparator class="mb-6" />

      <div class="flex items-center justify-between mb-6">
        <p class="text-xs text-white/42 tabular-nums">
          {{ lessons?.length || 0 }} aulas cadastradas
        </p>
        <UButton
          label="Nova aula"
          color="neutral"
          variant="outline"
          size="sm"
          @click="openCreate"
        />
      </div>

      <div class="overflow-x-auto">
        <table class="w-full text-sm">
          <thead>
            <tr class="border-b-2 border-[#27272a]">
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Título
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Slug
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Status
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Acesso
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Duração
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                XP
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Ações
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="l in lessons"
              :key="l.hashid"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3 text-white font-medium">
                {{ l.title }}
              </td>
              <td class="p-3 text-neutral-500 font-mono text-xs">
                {{ l.slug }}
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="statusColor[l.status] || 'text-white/45'"
                >
                  {{ l.status }}
                </span>
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="accessColor[l.access_level] || 'text-white/45'"
                >
                  {{ l.access_level }}
                </span>
              </td>
              <td class="p-3 text-neutral-400 tabular-nums">
                {{ l.duration_minutes ? `${l.duration_minutes}min` : '-' }}
              </td>
              <td class="p-3 text-neutral-400 tabular-nums">
                {{ l.xp || '-' }}
              </td>
              <td class="p-3">
                <div class="flex gap-2">
                  <UButton
                    label="Ver"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    @click="viewContent(l)"
                  />
                  <UButton
                    label="Editar"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    @click="openEdit(l)"
                  />
                  <UButton
                    label="Excluir"
                    size="xs"
                    color="error"
                    variant="ghost"
                    @click="confirmDelete = l"
                  />
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!lessons?.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhuma aula cadastrada.
      </p>
    </div>

    <!-- Create / Edit overlay -->
    <div
      v-if="showForm"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="showForm = false"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-lg mx-4 max-h-[90vh] overflow-y-auto">
        <h2 class="text-lg font-bold text-white mb-6">
          {{ editing ? 'Editar aula' : 'Nova aula' }}
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Título</label>
            <UInput
              v-model="form.title"
              placeholder="Título da aula"
              size="sm"
              class="w-full"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Slug</label>
            <UInput
              v-model="form.slug"
              placeholder="slug-da-aula"
              size="sm"
              class="w-full font-mono"
            />
          </div>
          <div v-if="!editing">
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Modulo</label>
            <select
              v-model="form.course_module_id"
              class="w-full bg-white/[0.03] border border-[#27272a] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/40"
            >
              <option
                v-for="m in modules"
                :key="m.hashid"
                :value="m.hashid"
              >
                {{ m.position }}. {{ m.title }}
              </option>
            </select>
          </div>
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Status</label>
              <select
                v-model="form.status"
                class="w-full bg-white/[0.03] border border-[#27272a] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/40"
              >
                <option value="draft">
                  Draft
                </option>
                <option value="published">
                  Published
                </option>
                <option value="archived">
                  Archived
                </option>
              </select>
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Acesso</label>
              <select
                v-model="form.access_level"
                class="w-full bg-white/[0.03] border border-[#27272a] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/40"
              >
                <option value="free">
                  Free
                </option>
                <option value="essential">
                  Essential
                </option>
                <option value="complete">
                  Complete
                </option>
              </select>
            </div>
          </div>
          <div class="grid grid-cols-3 gap-4">
            <div v-if="!editing">
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Posição</label>
              <UInput
                v-model.number="form.position"
                type="number"
                placeholder="1"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Duração (min)</label>
              <UInput
                v-model.number="form.duration_minutes"
                type="number"
                placeholder="0"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">XP</label>
              <UInput
                v-model.number="form.xp"
                type="number"
                placeholder="0"
                size="sm"
                class="w-full"
              />
            </div>
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Lab type</label>
            <UInput
              v-model="form.lab_type"
              placeholder="docker, browser, none..."
              size="sm"
              class="w-full"
            />
          </div>

          <!-- Room Mode -->
          <div
            v-if="editing"
            class="border border-white/[0.08] rounded-lg p-4 space-y-3"
          >
            <div class="flex items-center gap-3">
              <label class="relative inline-flex items-center cursor-pointer">
                <input
                  v-model="form.room_mode"
                  type="checkbox"
                  class="sr-only peer"
                >
                <div class="w-9 h-5 bg-white/10 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border after:border-white/20 after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:bg-green-500/60" />
              </label>
              <span class="text-xs font-bold tracking-widest uppercase text-white/60">Room Mode</span>
              <span
                v-if="form.room_mode"
                class="text-[10px] font-bold tracking-widest uppercase text-green-400"
              >ativo</span>
            </div>
            <p class="text-xs text-white/30">
              Ativa verificacao de tasks inline no estilo TryHackMe. Requer ao menos uma versao publicada da aula.
            </p>

            <div
              v-if="form.room_mode"
              class="space-y-2"
            >
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Tasks (JSON)</label>
              <textarea
                v-model="form.tasksJson"
                :placeholder="TASKS_TEMPLATE"
                rows="14"
                class="w-full bg-black/50 border border-[#27272a] rounded-md px-3 py-2 text-xs text-neutral-300 font-mono focus:outline-none focus:border-white/40 resize-y"
              />
              <p
                v-if="tasksJsonError"
                class="text-xs text-red-400"
              >
                {{ tasksJsonError }}
              </p>
              <p class="text-[10px] text-white/25">
                Cada task tem id, title e questions. Cada question tem id, text, type (text/no_answer/flag) e answer_hash (SHA-256 da resposta em lowercase). Use rake rooms:hash["resposta"] para gerar o hash.
              </p>
            </div>
          </div>

          <div class="flex justify-end gap-3 pt-2">
            <UButton
              label="Cancelar"
              color="neutral"
              variant="ghost"
              size="sm"
              @click="showForm = false"
            />
            <UButton
              type="submit"
              :label="editing ? 'Salvar' : 'Criar'"
              color="neutral"
              variant="outline"
              size="sm"
              :loading="saving"
            />
          </div>
        </form>
      </div>
    </div>

    <!-- View content overlay -->
    <div
      v-if="viewingContent"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="viewingContent = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-3xl mx-4 max-h-[85vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-lg font-bold text-white">
            {{ viewingContent.title }}
          </h2>
          <UButton
            label="Fechar"
            color="neutral"
            variant="ghost"
            size="xs"
            @click="viewingContent = null"
          />
        </div>

        <div class="flex gap-4 mb-4">
          <span
            class="text-[10.5px] font-bold tracking-widest uppercase"
            :class="statusColor[viewingContent.status] || 'text-white/45'"
          >
            {{ viewingContent.status }}
          </span>
          <span
            class="text-[10.5px] font-bold tracking-widest uppercase"
            :class="accessColor[viewingContent.access_level] || 'text-white/45'"
          >
            {{ viewingContent.access_level }}
          </span>
        </div>

        <div
          v-if="viewingContent.front_matter"
          class="mb-4"
        >
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-2">
            Front matter
          </p>
          <pre class="text-xs text-neutral-400 bg-black/50 rounded p-3 overflow-x-auto font-mono">{{ JSON.stringify(viewingContent.front_matter, null, 2) }}</pre>
        </div>

        <div
          v-if="viewingContent.content_html"
          class="prose prose-invert prose-sm max-w-none"
        >
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-2">
            Conteúdo (versão atual)
          </p>
          <div
            class="bg-black/50 rounded p-4 text-sm text-neutral-300 overflow-x-auto"
            v-html="sanitize(viewingContent.content_html)"
          />
        </div>
        <p
          v-else
          class="text-sm text-white/42"
        >
          Nenhuma versão publicada.
        </p>
      </div>
    </div>

    <!-- Delete confirmation overlay -->
    <div
      v-if="confirmDelete"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="confirmDelete = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-sm mx-4">
        <h2 class="text-lg font-bold text-white mb-2">
          Excluir aula
        </h2>
        <p class="text-sm text-neutral-400 mb-6">
          Tem certeza que deseja excluir <span class="text-white font-medium">{{ confirmDelete.title }}</span>? Essa ação não pode ser desfeita.
        </p>
        <div class="flex justify-end gap-3">
          <UButton
            label="Cancelar"
            color="neutral"
            variant="ghost"
            size="sm"
            @click="confirmDelete = null"
          />
          <UButton
            label="Excluir"
            color="error"
            variant="outline"
            size="sm"
            :loading="deleting"
            @click="doDelete"
          />
        </div>
      </div>
    </div>
  </div>
</template>
