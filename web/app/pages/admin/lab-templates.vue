<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()
const toast = useToast()

interface LabTemplate {
  id: string
  name: string
  docker_image: string
  ram_limit: number
  exposed_ports: number[]
  description: string | null
  difficulty: string
  category: string | null
}

const { data: templates, refresh } = await useAsyncData('admin-lab-templates', () =>
  $api<LabTemplate[]>('/v1/admin/lab_templates')
)

const showForm = ref(false)
const editing = ref<LabTemplate | null>(null)
const saving = ref(false)
const confirmDelete = ref<LabTemplate | null>(null)
const deleting = ref(false)

const portsInput = ref('')

const form = reactive({
  name: '',
  docker_image: '',
  ram_limit: 512,
  description: '',
  difficulty: 'beginner',
  category: ''
})

const difficultyColor: Record<string, string> = {
  beginner: 'text-green-400',
  intermediate: 'text-yellow-400',
  advanced: 'text-red-400'
}

function openCreate() {
  editing.value = null
  form.name = ''
  form.docker_image = ''
  form.ram_limit = 512
  form.description = ''
  form.difficulty = 'beginner'
  form.category = ''
  portsInput.value = '80'
  showForm.value = true
}

function openEdit(t: LabTemplate) {
  editing.value = t
  form.name = t.name
  form.docker_image = t.docker_image
  form.ram_limit = t.ram_limit
  form.description = t.description || ''
  form.difficulty = t.difficulty
  form.category = t.category || ''
  portsInput.value = (t.exposed_ports || []).join(', ')
  showForm.value = true
}

function parsePorts(): number[] {
  return portsInput.value
    .split(/[,\s]+/)
    .map(s => parseInt(s.trim()))
    .filter(n => !isNaN(n) && n > 0 && n <= 65535)
}

async function save() {
  saving.value = true
  try {
    const body = {
      lab_template: {
        name: form.name,
        docker_image: form.docker_image,
        ram_limit: form.ram_limit,
        exposed_ports: parsePorts(),
        description: form.description || null,
        difficulty: form.difficulty,
        category: form.category || null
      }
    }
    if (editing.value) {
      await $api(`/v1/admin/lab_templates/${editing.value.id}`, { method: 'PUT', body })
      toast.add({ title: 'Template atualizado', color: 'success' })
    } else {
      await $api('/v1/admin/lab_templates', { method: 'POST', body })
      toast.add({ title: 'Template criado', color: 'success' })
    }
    showForm.value = false
    await refresh()
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string> | string>>
    const errData = err?.data?.error
    const msg = (typeof errData === 'object' ? errData?.message : errData) || 'Erro ao salvar'
    toast.add({ title: msg, color: 'error' })
  } finally {
    saving.value = false
  }
}

async function doDelete() {
  if (!confirmDelete.value) return
  deleting.value = true
  try {
    await $api(`/v1/admin/lab_templates/${confirmDelete.value.id}`, { method: 'DELETE' })
    toast.add({ title: 'Template excluido', color: 'neutral' })
    confirmDelete.value = null
    await refresh()
  } catch {
    toast.add({ title: 'Erro ao excluir', color: 'error' })
  } finally {
    deleting.value = false
  }
}
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Lab Templates
      </h1>

      <nav class="flex gap-4 text-xs font-bold tracking-widest uppercase text-white/42 mb-8 flex-wrap">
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
        >Modulos</NuxtLink>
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
          class="text-white"
        >Lab Templates</NuxtLink>
        <NuxtLink
          to="/admin/lab-sessions"
          class="hover:text-white/60"
        >Lab Sessions</NuxtLink>
      </nav>

      <USeparator class="mb-6" />

      <div class="flex items-center justify-between mb-6">
        <p class="text-xs text-white/42 tabular-nums">
          {{ templates?.length || 0 }} templates
        </p>
        <UButton
          label="Novo Template"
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
                Nome
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Docker Image
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                RAM
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Portas
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Dificuldade
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Categoria
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Acoes
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="t in templates"
              :key="t.id"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3 text-white font-medium">
                {{ t.name }}
              </td>
              <td class="p-3 text-neutral-400 font-mono text-xs">
                {{ t.docker_image }}
              </td>
              <td class="p-3 text-neutral-400 tabular-nums text-xs">
                {{ t.ram_limit }}MB
              </td>
              <td class="p-3">
                <div class="flex gap-1 flex-wrap">
                  <span
                    v-for="port in t.exposed_ports"
                    :key="port"
                    class="text-xs font-mono px-1.5 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/50"
                  >{{ port }}</span>
                </div>
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="difficultyColor[t.difficulty] || 'text-white/45'"
                >
                  {{ t.difficulty }}
                </span>
              </td>
              <td class="p-3 text-neutral-500 text-xs">
                {{ t.category || '-' }}
              </td>
              <td class="p-3">
                <div class="flex gap-2">
                  <UButton
                    label="Editar"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    @click="openEdit(t)"
                  />
                  <UButton
                    label="Excluir"
                    size="xs"
                    color="error"
                    variant="ghost"
                    @click="confirmDelete = t"
                  />
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!templates?.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhum template cadastrado.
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
          {{ editing ? 'Editar Template' : 'Novo Template' }}
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Nome</label>
            <UInput
              v-model="form.name"
              placeholder="DVWA, Juice Shop..."
              size="sm"
              class="w-full"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Docker Image</label>
            <UInput
              v-model="form.docker_image"
              placeholder="vulnerables/web-dvwa"
              size="sm"
              class="w-full font-mono"
            />
          </div>
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">RAM Limit (MB)</label>
              <UInput
                v-model.number="form.ram_limit"
                type="number"
                placeholder="512"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Portas (separar por virgula)</label>
              <UInput
                v-model="portsInput"
                placeholder="80, 3306"
                size="sm"
                class="w-full font-mono"
              />
            </div>
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Descricao</label>
            <textarea
              v-model="form.description"
              placeholder="Descricao do lab..."
              rows="3"
              class="w-full bg-white/[0.03] border border-[#27272a] rounded-md px-3 py-2 text-sm text-white focus:outline-none focus:border-white/40 resize-none"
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
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Categoria</label>
              <UInput
                v-model="form.category"
                placeholder="web, infra..."
                size="sm"
                class="w-full"
              />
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

    <!-- Delete confirmation -->
    <div
      v-if="confirmDelete"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="confirmDelete = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-sm mx-4">
        <h2 class="text-lg font-bold text-white mb-2">
          Excluir template
        </h2>
        <p class="text-sm text-neutral-400 mb-6">
          Excluir <span class="text-white font-medium">{{ confirmDelete.name }}</span>?
          Labs ativos usando este template nao serao afetados.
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
