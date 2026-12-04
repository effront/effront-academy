<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()
const toast = useToast()

interface Entitlement {
  id: string
  user: { id: string, name: string, email: string }
  tier: string
  starts_at: string
  expires_at: string | null
  source: string | null
  active: boolean
}

const { data: entitlements, refresh } = await useAsyncData('admin-entitlements', () =>
  $api<Entitlement[]>('/v1/admin/entitlements')
)

const tierFilter = ref('')
const statusFilter = ref('')

const filtered = computed(() => {
  let list = entitlements.value || []
  if (tierFilter.value) {
    list = list.filter(e => e.tier === tierFilter.value)
  }
  if (statusFilter.value === 'active') {
    list = list.filter(e => e.active)
  } else if (statusFilter.value === 'expired') {
    list = list.filter(e => !e.active)
  }
  return list
})

const tierColor: Record<string, string> = {
  free: 'text-green-400',
  essential: 'text-yellow-400',
  complete: 'text-purple-400'
}

const showForm = ref(false)
const editing = ref<Entitlement | null>(null)
const saving = ref(false)
const confirmRevoke = ref<Entitlement | null>(null)
const revoking = ref(false)

const form = reactive({
  user_email: '',
  tier: 'essential',
  starts_at: new Date().toISOString().split('T')[0],
  expires_at: '',
  source: 'manual'
})

function openCreate() {
  editing.value = null
  form.user_email = ''
  form.tier = 'essential'
  form.starts_at = new Date().toISOString().split('T')[0]
  form.expires_at = ''
  form.source = 'manual'
  showForm.value = true
}

function openEdit(e: Entitlement) {
  editing.value = e
  form.user_email = e.user.email
  form.tier = e.tier
  form.starts_at = e.starts_at ? e.starts_at.split('T')[0]! : ''
  form.expires_at = e.expires_at ? e.expires_at.split('T')[0]! : ''
  form.source = e.source || 'manual'
  showForm.value = true
}

async function save() {
  saving.value = true
  try {
    const body = {
      entitlement: {
        user_email: form.user_email,
        tier: form.tier,
        starts_at: form.starts_at || null,
        expires_at: form.expires_at || null,
        source: form.source || 'manual'
      }
    }
    if (editing.value) {
      await $api(`/v1/admin/entitlements/${editing.value.id}`, { method: 'PUT', body })
      toast.add({ title: 'Entitlement atualizado', color: 'success' })
    } else {
      await $api('/v1/admin/entitlements', { method: 'POST', body })
      toast.add({ title: 'Plano concedido', color: 'success' })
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

async function doRevoke() {
  if (!confirmRevoke.value) return
  revoking.value = true
  try {
    await $api(`/v1/admin/entitlements/${confirmRevoke.value.id}`, { method: 'DELETE' })
    toast.add({ title: 'Entitlement revogado', color: 'neutral' })
    confirmRevoke.value = null
    await refresh()
  } catch {
    toast.add({ title: 'Erro ao revogar', color: 'error' })
  } finally {
    revoking.value = false
  }
}
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Entitlements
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
          class="text-white"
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

      <div class="flex items-center justify-between mb-6 gap-4 flex-wrap">
        <div class="flex items-center gap-3">
          <p class="text-xs text-white/42 tabular-nums">
            {{ filtered.length }} entitlements
          </p>
          <select
            v-model="tierFilter"
            class="bg-white/[0.03] border border-[#27272a] rounded-md px-2 py-1 text-xs text-white focus:outline-none"
          >
            <option value="">
              Todos os tiers
            </option>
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
          <select
            v-model="statusFilter"
            class="bg-white/[0.03] border border-[#27272a] rounded-md px-2 py-1 text-xs text-white focus:outline-none"
          >
            <option value="">
              Todos
            </option>
            <option value="active">
              Ativos
            </option>
            <option value="expired">
              Expirados
            </option>
          </select>
        </div>
        <UButton
          label="Conceder Plano"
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
                Usuario
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Tier
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Inicio
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Expira
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Fonte
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Status
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Acoes
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="e in filtered"
              :key="e.id"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3">
                <p class="text-white font-medium text-sm">
                  {{ e.user.name }}
                </p>
                <p class="text-neutral-500 text-xs font-mono">
                  {{ e.user.email }}
                </p>
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="tierColor[e.tier] || 'text-white/45'"
                >
                  {{ e.tier }}
                </span>
              </td>
              <td class="p-3 text-neutral-400 text-xs tabular-nums">
                {{ e.starts_at ? new Date(e.starts_at).toLocaleDateString('pt-BR') : '-' }}
              </td>
              <td class="p-3 text-neutral-400 text-xs tabular-nums">
                {{ e.expires_at ? new Date(e.expires_at).toLocaleDateString('pt-BR') : 'Vitalicio' }}
              </td>
              <td class="p-3 text-neutral-500 text-xs">
                {{ e.source || '-' }}
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="e.active ? 'text-green-400' : 'text-red-400'"
                >
                  {{ e.active ? 'Ativo' : 'Expirado' }}
                </span>
              </td>
              <td class="p-3">
                <div class="flex gap-2">
                  <UButton
                    label="Editar"
                    size="xs"
                    color="neutral"
                    variant="ghost"
                    @click="openEdit(e)"
                  />
                  <UButton
                    label="Revogar"
                    size="xs"
                    color="error"
                    variant="ghost"
                    @click="confirmRevoke = e"
                  />
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!filtered.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhum entitlement encontrado.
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
          {{ editing ? 'Editar Entitlement' : 'Conceder Plano' }}
        </h2>

        <form
          class="space-y-4"
          @submit.prevent="save"
        >
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Email do usuario</label>
            <UInput
              v-model="form.user_email"
              placeholder="email@exemplo.com"
              size="sm"
              class="w-full"
              :disabled="!!editing"
            />
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Tier</label>
            <select
              v-model="form.tier"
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
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Inicio</label>
              <UInput
                v-model="form.starts_at"
                type="date"
                size="sm"
                class="w-full"
              />
            </div>
            <div>
              <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Expira (vazio = vitalicio)</label>
              <UInput
                v-model="form.expires_at"
                type="date"
                size="sm"
                class="w-full"
              />
            </div>
          </div>
          <div>
            <label class="block text-xs font-bold tracking-widest uppercase text-white/42 mb-1">Fonte</label>
            <UInput
              v-model="form.source"
              placeholder="manual, voucher, hotmart..."
              size="sm"
              class="w-full"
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
              :label="editing ? 'Salvar' : 'Conceder'"
              color="neutral"
              variant="outline"
              size="sm"
              :loading="saving"
            />
          </div>
        </form>
      </div>
    </div>

    <!-- Revoke confirmation -->
    <div
      v-if="confirmRevoke"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="confirmRevoke = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-sm mx-4">
        <h2 class="text-lg font-bold text-white mb-2">
          Revogar plano
        </h2>
        <p class="text-sm text-neutral-400 mb-6">
          Revogar plano <span class="text-white font-medium uppercase">{{ confirmRevoke.tier }}</span> de
          <span class="text-white font-medium">{{ confirmRevoke.user.name }}</span>?
        </p>
        <div class="flex justify-end gap-3">
          <UButton
            label="Cancelar"
            color="neutral"
            variant="ghost"
            size="sm"
            @click="confirmRevoke = null"
          />
          <UButton
            label="Revogar"
            color="error"
            variant="outline"
            size="sm"
            :loading="revoking"
            @click="doRevoke"
          />
        </div>
      </div>
    </div>
  </div>
</template>
