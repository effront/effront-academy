<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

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

const search = ref('')
const moduleFilter = ref('')

const { data: lessons } = await useAsyncData('admin-content', () =>
  $api<AdminLesson[]>('/v1/admin/lessons')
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
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Conteúdo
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
          class="hover:text-white/60"
        >Aulas</NuxtLink>
        <NuxtLink
          to="/admin/content"
          class="text-white"
        >Conteúdo</NuxtLink>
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
                  {{ l.has_content ? 'Sim' : 'Nao' }}
                </span>
              </td>
              <td class="p-3">
                <NuxtLink
                  :to="`/admin/aulas/${l.hashid}/edit`"
                  class="text-xs text-white/60 hover:text-white underline-offset-4 hover:underline"
                >
                  Editar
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
    </div>
  </div>
</template>
