<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()
const toast = useToast()

interface AdminCertification {
  hashid: string
  slug: string
  title: string
  abbreviation: string
  description: string
  exam_duration_days: number
  report_deadline_days: number
  passing_score: number
  voucher_price: number | null
  status: string
  badge_image_url: string | null
  required_path: { hashid: string, title: string, slug: string } | null
}

const { data: certifications, refresh } = useAsyncData('admin-certifications', () =>
  $api<AdminCertification[]>('/v1/admin/certifications'),
{ server: false }
)

const statusColor = new Map<string, string>([
  ['published', 'text-green-400'],
  ['draft', 'text-yellow-400'],
  ['archived', 'text-red-400']
])

const showForm = ref(false)
const editing = ref<AdminCertification | null>(null)
const saving = ref(false)
const confirmDelete = ref<AdminCertification | null>(null)
const deleting = ref(false)

const form = reactive({
  title: '',
  slug: '',
  abbreviation: '',
  description: '',
  exam_duration_days: 7,
  report_deadline_days: 7,
  passing_score: 70,
  voucher_price: '',
  status: 'draft'
})

function openCreate() {
  editing.value = null
  form.title = ''
  form.slug = ''
  form.abbreviation = ''
  form.description = ''
  form.exam_duration_days = 7
  form.report_deadline_days = 7
  form.passing_score = 70
  form.voucher_price = ''
  form.status = 'draft'
  showForm.value = true
}

function openEdit(c: AdminCertification) {
  editing.value = c
  form.title = c.title
  form.slug = c.slug
  form.abbreviation = c.abbreviation
  form.description = c.description || ''
  form.exam_duration_days = c.exam_duration_days
  form.report_deadline_days = c.report_deadline_days
  form.passing_score = c.passing_score
  form.voucher_price = c.voucher_price !== null ? String(c.voucher_price) : ''
  form.status = c.status
  showForm.value = true
}

async function save() {
  saving.value = true
  try {
    const body = {
      certification: {
        title: form.title,
        slug: form.slug,
        abbreviation: form.abbreviation,
        description: form.description,
        exam_duration_days: form.exam_duration_days,
        report_deadline_days: form.report_deadline_days,
        passing_score: form.passing_score,
        voucher_price: form.voucher_price ? Number(form.voucher_price) : null,
        status: form.status
      }
    }
    if (editing.value) {
      await $api(`/v1/admin/certifications/${editing.value.slug}`, { method: 'PATCH', body })
      toast.add({ title: 'Certificação atualizada', color: 'success' })
    } else {
      await $api('/v1/admin/certifications', { method: 'POST', body })
      toast.add({ title: 'Certificação criada', color: 'success' })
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
    await $api(`/v1/admin/certifications/${confirmDelete.value.slug}`, { method: 'DELETE' })
    toast.add({ title: 'Certificação excluída', color: 'neutral' })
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
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-6">
      Certificações
    </h1>

    <div class="flex items-center justify-between mb-6">
      <p class="text-xs text-white/42 tabular-nums">
        {{ certifications?.length || 0 }} certificações cadastradas
      </p>
      <UButton
        label="Nova certificação"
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
              Slug
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Título
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Sigla
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Status
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Preço
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Ações
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="c in certifications"
            :key="c.hashid"
            class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
          >
            <td class="p-3 text-neutral-500 font-mono text-xs">
              {{ c.slug }}
            </td>
            <td class="p-3 text-white font-medium">
              {{ c.title }}
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase text-white/60"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ c.abbreviation }}
              </span>
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase"
                :class="statusColor.get(c.status) ?? 'text-white/45'"
              >
                {{ c.status }}
              </span>
            </td>
            <td class="p-3 text-neutral-400 text-xs tabular-nums">
              {{ c.voucher_price !== null ? `R$ ${c.voucher_price}` : '-' }}
            </td>
            <td class="p-3">
              <div class="flex gap-2">
                <UButton
                  label="Editar"
                  size="xs"
                  color="neutral"
                  variant="ghost"
                  @click="openEdit(c)"
                />
                <UButton
                  label="Excluir"
                  size="xs"
                  color="error"
                  variant="ghost"
                  @click="confirmDelete = c"
                />
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-if="!certifications?.length"
      class="text-sm text-white/42 mt-4"
    >
      Nenhuma certificação cadastrada.
    </p>

    <!-- Create / Edit overlay -->
    <div
      v-if="showForm"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="showForm = false"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-lg mx-4 max-h-[90vh] overflow-y-auto">
        <h2 class="text-lg font-bold text-white mb-6">
          {{ editing ? 'Editar certificação' : 'Nova certificação' }}
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Título</label>
            <UInput
              v-model="form.title"
              placeholder="Effront Web Penetration Tester"
              size="sm"
              class="w-full"
            />
          </div>
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Slug</label>
              <UInput
                v-model="form.slug"
                placeholder="ewpt"
                size="sm"
                class="w-full font-mono"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Sigla</label>
              <UInput
                v-model="form.abbreviation"
                placeholder="EWPT"
                size="sm"
                class="w-full font-mono"
              />
            </div>
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Descrição</label>
            <textarea
              v-model="form.description"
              placeholder="Descrição da certificação..."
              rows="3"
              class="w-full bg-[#18181b] border border-[#27272a] rounded-md px-3 py-2 text-sm text-white placeholder-white/25 focus:outline-none focus:border-white/40 resize-y"
            />
          </div>
          <div class="grid grid-cols-3 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Duração lab (dias)</label>
              <UInput
                v-model.number="form.exam_duration_days"
                type="number"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Prazo relatório (dias)</label>
              <UInput
                v-model.number="form.report_deadline_days"
                type="number"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Nota mínima (%)</label>
              <UInput
                v-model.number="form.passing_score"
                type="number"
                size="sm"
                class="w-full"
              />
            </div>
          </div>
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Preço voucher (vazio = a definir)</label>
              <UInput
                v-model="form.voucher_price"
                placeholder="299.90"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Status</label>
              <select
                v-model="form.status"
                class="w-full bg-[#18181b] border border-[#27272a] rounded-md px-3 py-1.5 text-sm text-white focus:outline-none focus:border-white/40"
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
          Excluir certificação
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
