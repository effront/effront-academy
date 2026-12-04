<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()

interface AdminModule {
  hashid: string
  slug: string
  title: string
  description: string
  position: number
}

const { data: modules, refresh } = await useAsyncData('admin-modulos', () =>
  $api<AdminModule[]>('/v1/admin/course_modules')
)

// Modal state
const showForm = ref(false)
const editing = ref<AdminModule | null>(null)
const saving = ref(false)
const confirmDelete = ref<AdminModule | null>(null)
const deleting = ref(false)

// Form fields
const form = reactive({
  title: '',
  slug: '',
  description: '',
  position: 0
})

function openCreate() {
  editing.value = null
  form.title = ''
  form.slug = ''
  form.description = ''
  form.position = (modules.value?.length || 0) + 1
  showForm.value = true
}

function openEdit(m: AdminModule) {
  editing.value = m
  form.title = m.title
  form.slug = m.slug
  form.description = m.description || ''
  form.position = m.position
  showForm.value = true
}

async function save() {
  saving.value = true
  try {
    const body = {
      course_module: {
        title: form.title,
        slug: form.slug,
        description: form.description,
        position: form.position
      }
    }
    if (editing.value) {
      await $api(`/v1/admin/course_modules/${editing.value.slug}`, {
        method: 'PATCH',
        body
      })
    } else {
      await $api('/v1/admin/course_modules', {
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
    await $api(`/v1/admin/course_modules/${confirmDelete.value.slug}`, {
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
        Módulos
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
          class="text-white"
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
          {{ modules?.length || 0 }} modulos cadastrados
        </p>
        <UButton
          label="Novo modulo"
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
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03] w-16">
                #
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Título
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Slug
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Descrição
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Ações
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="m in modules"
              :key="m.hashid"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3 text-neutral-500 tabular-nums font-mono text-xs">
                {{ m.position }}
              </td>
              <td class="p-3 text-white font-medium">
                {{ m.title }}
              </td>
              <td class="p-3 text-neutral-500 font-mono text-xs">
                {{ m.slug }}
              </td>
              <td class="p-3 text-neutral-400 max-w-xs truncate">
                {{ m.description || '-' }}
              </td>
              <td class="p-3">
                <div class="flex gap-2">
                  <UButton
                    label="Editar"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    @click="openEdit(m)"
                  />
                  <UButton
                    label="Excluir"
                    size="xs"
                    color="error"
                    variant="ghost"
                    @click="confirmDelete = m"
                  />
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!modules?.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhum modulo cadastrado.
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
          {{ editing ? 'Editar modulo' : 'Novo modulo' }}
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Título</label>
            <UInput
              v-model="form.title"
              placeholder="Título do módulo"
              size="sm"
              class="w-full"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Slug</label>
            <UInput
              v-model="form.slug"
              placeholder="slug-do-modulo"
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
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Posição</label>
            <UInput
              v-model.number="form.position"
              type="number"
              placeholder="1"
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
          Excluir módulo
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
