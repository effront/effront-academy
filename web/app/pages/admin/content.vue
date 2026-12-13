<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()

interface AdminLesson {
  hashid: string
  slug: string
  title: string
  status: string
  has_content: boolean
  course_module?: {
    hashid: string
    title: string
  }
}

const { sanitize } = useSanitize()

const search = ref('')
const moduleFilter = ref('')

interface LessonDetail extends AdminLesson {
  content_html: string | null
  front_matter: Record<string, unknown> | null
}

const viewingContent = ref<LessonDetail | null>(null)
const loadingContent = ref(false)

async function viewContent(l: AdminLesson) {
  loadingContent.value = true
  try {
    viewingContent.value = await $api<LessonDetail>(`/v1/admin/lessons/${l.hashid}`)
  } finally {
    loadingContent.value = false
  }
}

const { data: lessons } = useAsyncData('admin-content', () =>
  $api<AdminLesson[]>('/v1/admin/lessons'),
{ server: false }
)

const modules = computed(() => {
  const set = new Set<string>()
  for (const l of lessons.value || []) {
    if (l.course_module?.title) {
      set.add(l.course_module.title)
    }
  }
  return Array.from(set).sort()
})

const filtered = computed(() => {
  let list = lessons.value || []
  if (search.value.trim()) {
    const q = search.value.toLowerCase()
    list = list.filter(l =>
      l.title.toLowerCase().includes(q) || l.slug.toLowerCase().includes(q)
    )
  }
  if (moduleFilter.value) {
    list = list.filter(l => l.course_module?.title === moduleFilter.value)
  }
  return list
})

const statusColor: Record<string, string> = {
  published: 'text-green-400',
  draft: 'text-yellow-400',
  archived: 'text-neutral-500'
}
</script>

<template>
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-6">
      Conteúdo
    </h1>

    <div class="flex flex-col sm:flex-row gap-3 mb-6">
      <UInput
        v-model="search"
        placeholder="Buscar por título ou slug..."
        size="sm"
        class="max-w-xs"
      />
      <select
        v-model="moduleFilter"
        class="bg-white/[0.03] border border-white/[0.08] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/30"
      >
        <option value="">
          Todos os módulos
        </option>
        <option
          v-for="m in modules"
          :key="m"
          :value="m"
        >
          {{ m }}
        </option>
      </select>
    </div>

    <p class="text-xs text-white/42 mb-4 tabular-nums">
      {{ filtered.length }} de {{ lessons?.length || 0 }} aulas
    </p>

    <div class="overflow-x-auto">
      <table class="w-full text-sm">
        <thead>
          <tr class="border-b-2 border-[#27272a]">
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Título
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Módulo
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Slug
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Status
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Conteúdo
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Ação
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="l in filtered"
            :key="l.hashid"
            class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
          >
            <td class="p-3 text-white">
              {{ l.title }}
            </td>
            <td class="p-3 text-neutral-400 text-xs">
              {{ l.course_module?.title || '-' }}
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
                :class="l.has_content ? 'text-green-400' : 'text-white/25'"
              >
                {{ l.has_content ? 'Sim' : 'Não' }}
              </span>
            </td>
            <td class="p-3 space-x-2">
              <button
                class="text-xs text-white/60 hover:text-white underline-offset-4 hover:underline"
                @click="viewContent(l)"
              >
                Ver
              </button>
              <NuxtLink
                :to="`/aulas/${l.hashid}`"
                target="_blank"
                class="text-xs text-white/60 hover:text-white underline-offset-4 hover:underline"
              >
                Abrir
              </NuxtLink>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-if="!filtered.length"
      class="text-sm text-white/42 mt-4"
    >
      Nenhuma aula encontrada.
    </p>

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
        <div
          v-if="viewingContent.content_html"
          class="prose prose-invert prose-sm max-w-none"
        >
          <!-- codacy:ignore:javascript.vue.security.vue-v-html.vue-v-html - content sanitized via DOMPurify -->
          <!-- nosemgrep: javascript.vue.security.vue-v-html.vue-v-html -->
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

    <!-- Loading overlay -->
    <div
      v-if="loadingContent"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/50"
    >
      <div class="text-white/60 text-sm">
        Carregando conteúdo...
      </div>
    </div>
  </div>
</template>
