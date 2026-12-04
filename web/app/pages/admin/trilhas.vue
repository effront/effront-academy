<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()

interface AdminPath {
  hashid: string
  slug: string
  title: string
  description: string
  difficulty: string
  status: string
  estimated_hours: number | null
}

const { data: paths, refresh } = await useAsyncData('admin-trilhas', () =>
  $api<AdminPath[]>('/v1/admin/learning_paths')
)

const statusColor: Record<string, string> = {
  published: 'text-green-400',
  draft: 'text-yellow-400',
  archived: 'text-neutral-500'
}

const diffColor: Record<string, string> = {
  beginner: 'text-blue-400',
  intermediate: 'text-yellow-400',
  advanced: 'text-red-400'
}

// Modal state
const showForm = ref(false)
const editing = ref<AdminPath | null>(null)
const saving = ref(false)
const confirmDelete = ref<AdminPath | null>(null)
const deleting = ref(false)

// Form fields
const form = reactive({
  title: '',
  slug: '',
  description: '',
  difficulty: 'beginner',
  status: 'draft',
  estimated_hours: null as number | null
})

function openCreate() {
  editing.value = null
  form.title = ''
  form.slug = ''
  form.description = ''
  form.difficulty = 'beginner'
  form.status = 'draft'
  form.estimated_hours = null
  showForm.value = true
}

function openEdit(p: AdminPath) {
  editing.value = p
  form.title = p.title
  form.slug = p.slug
  form.description = p.description || ''
  form.difficulty = p.difficulty
  form.status = p.status
  form.estimated_hours = p.estimated_hours
  showForm.value = true
}

async function save() {
  saving.value = true
  try {
    const body = {
      learning_path: {
        title: form.title,
        slug: form.slug,
        description: form.description,
        difficulty: form.difficulty,
        status: form.status,
        estimated_hours: form.estimated_hours
      }
    }
    if (editing.value) {
      await $api(`/v1/admin/learning_paths/${editing.value.slug}`, {
        method: 'PATCH',
        body
      })
    } else {
      await $api('/v1/admin/learning_paths', {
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
    await $api(`/v1/admin/learning_paths/${confirmDelete.value.slug}`, {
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
        Trilhas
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
          class="text-white"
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
          {{ paths?.length || 0 }} trilhas cadastradas
        </p>
        <UButton
          label="Nova trilha"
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
                Dificuldade
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Status
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Horas
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Ações
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="p in paths"
              :key="p.hashid"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3 text-white font-medium">
                {{ p.title }}
              </td>
              <td class="p-3 text-neutral-500 font-mono text-xs">
                {{ p.slug }}
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="diffColor[p.difficulty] || 'text-white/45'"
                >
                  {{ p.difficulty }}
                </span>
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="statusColor[p.status] || 'text-white/45'"
                >
                  {{ p.status }}
                </span>
              </td>
              <td class="p-3 text-neutral-400 tabular-nums">
                {{ p.estimated_hours || '-' }}
              </td>
              <td class="p-3">
                <div class="flex gap-2">
                  <UButton
                    label="Editar"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    @click="openEdit(p)"
                  />
                  <UButton
                    label="Excluir"
                    size="xs"
                    color="error"
                    variant="ghost"
                    @click="confirmDelete = p"
                  />
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!paths?.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhuma trilha cadastrada.
      </p>
    </div>

    <!-- Create / Edit overlay -->
    <div
      v-if="showForm"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="showForm = false"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-lg mx-4">
        <h2 class="text-lg font-bold text-white mb-6">
          {{ editing ? 'Editar trilha' : 'Nova trilha' }}
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Título</label>
            <UInput
              v-model="form.title"
              placeholder="Título da trilha"
              size="sm"
              class="w-full"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Slug</label>
            <UInput
              v-model="form.slug"
              placeholder="slug-da-trilha"
              size="sm"
              class="w-full font-mono"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Descrição</label>
            <UInput
              v-model="form.description"
              placeholder="Descrição..."
              size="sm"
              class="w-full"
            />
          </div>
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Dificuldade</label>
              <select
                v-model="form.difficulty"
                class="w-full bg-white/[0.03] border border-[#27272a] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/40"
              >
                <option value="beginner">
                  Beginner
                </option>
                <option value="intermediate">
                  Intermediate
                </option>
                <option value="advanced">
                  Advanced
                </option>
              </select>
            </div>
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
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Horas estimadas</label>
            <UInput
              v-model.number="form.estimated_hours"
              type="number"
              placeholder="0"
              size="sm"
              class="w-full max-w-[120px]"
            />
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

    <!-- Delete confirmation overlay -->
    <div
      v-if="confirmDelete"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="confirmDelete = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-sm mx-4">
        <h2 class="text-lg font-bold text-white mb-2">
          Excluir trilha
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
