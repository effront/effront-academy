<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()
const toast = useToast()

interface InviteUser {
  id: string
  name: string
  email: string
}

interface InviteCode {
  id: string
  token: string
  max_uses: number
  uses_count: number
  available: boolean
  revoked: boolean
  created_at: string
  revoked_at: string | null
  users: InviteUser[]
}

const { data: codes, refresh } = useAsyncData('admin-invite-codes', () =>
  $api<InviteCode[]>('/v1/admin/invite_codes'),
{ server: false }
)

const statusFilter = ref('')

const filtered = computed(() => {
  const list = codes.value || []
  if (statusFilter.value === 'available') return list.filter(c => c.available)
  if (statusFilter.value === 'exhausted') return list.filter(c => !c.available && !c.revoked)
  if (statusFilter.value === 'revoked') return list.filter(c => c.revoked)
  return list
})

const stats = computed(() => {
  const all = codes.value || []
  return {
    total: all.length,
    available: all.filter(c => c.available).length,
    exhausted: all.filter(c => !c.available && !c.revoked).length,
    revoked: all.filter(c => c.revoked).length
  }
})

const showForm = ref(false)
const creating = ref(false)
const formMaxUses = ref(1)
const formQuantity = ref(1)

async function generateCodes() {
  creating.value = true
  try {
    const qty = Math.max(1, Math.min(formQuantity.value, 50))
    const promises = Array.from({ length: qty }, () =>
      $api('/v1/admin/invite_codes', {
        method: 'POST',
        body: { max_uses: formMaxUses.value }
      })
    )
    await Promise.all(promises)
    toast.add({ title: `${qty} codigo(s) gerado(s)`, color: 'success' })
    showForm.value = false
    formMaxUses.value = 1
    formQuantity.value = 1
    refresh()
  } catch {
    toast.add({ title: 'Erro ao gerar codigos', color: 'error' })
  } finally {
    creating.value = false
  }
}

const confirmRevoke = ref<InviteCode | null>(null)
const revoking = ref(false)

async function revokeCode() {
  if (!confirmRevoke.value) return
  revoking.value = true
  try {
    await $api(`/v1/admin/invite_codes/${confirmRevoke.value.id}/revoke`, { method: 'PATCH' })
    toast.add({ title: 'Codigo revogado', color: 'success' })
    confirmRevoke.value = null
    refresh()
  } catch {
    toast.add({ title: 'Erro ao revogar', color: 'error' })
  } finally {
    revoking.value = false
  }
}

function copyToken(token: string) {
  navigator.clipboard.writeText(token)
  toast.add({ title: 'Codigo copiado', color: 'success' })
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR', {
    day: '2-digit', month: '2-digit', year: 'numeric',
    hour: '2-digit', minute: '2-digit'
  })
}
</script>

<template>
  <div>
    <div class="flex items-center justify-between mb-6">
      <div>
        <h1 class="text-xl font-bold text-white">
          Codigos de Convite
        </h1>
        <p class="text-xs text-white/35 mt-1">
          Gere e gerencie codigos de convite para novos usuarios
        </p>
      </div>
      <button
        class="flex items-center gap-2 px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all"
        @click="showForm = true"
      >
        <UIcon
          name="i-lucide-plus"
          class="w-4 h-4"
        />
        Gerar codigos
      </button>
    </div>

    <!-- Stats -->
    <div class="grid grid-cols-2 sm:grid-cols-4 gap-3 mb-6">
      <div class="rounded-xl p-4 border border-white/[0.06] bg-white/[0.02]">
        <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
          Total
        </p>
        <p class="text-2xl font-bold text-white tabular-nums">
          {{ stats.total }}
        </p>
      </div>
      <div class="rounded-xl p-4 border border-white/[0.06] bg-white/[0.02]">
        <p class="text-[10px] font-bold tracking-widest uppercase text-green-400/60 mb-1">
          Disponiveis
        </p>
        <p class="text-2xl font-bold text-green-400 tabular-nums">
          {{ stats.available }}
        </p>
      </div>
      <div class="rounded-xl p-4 border border-white/[0.06] bg-white/[0.02]">
        <p class="text-[10px] font-bold tracking-widest uppercase text-yellow-400/60 mb-1">
          Esgotados
        </p>
        <p class="text-2xl font-bold text-yellow-400 tabular-nums">
          {{ stats.exhausted }}
        </p>
      </div>
      <div class="rounded-xl p-4 border border-white/[0.06] bg-white/[0.02]">
        <p class="text-[10px] font-bold tracking-widest uppercase text-red-400/60 mb-1">
          Revogados
        </p>
        <p class="text-2xl font-bold text-red-400 tabular-nums">
          {{ stats.revoked }}
        </p>
      </div>
    </div>

    <!-- Filters -->
    <div class="flex items-center gap-3 mb-4">
      <select
        v-model="statusFilter"
        class="bg-[#18181b] border border-white/[0.08] rounded-lg px-3 py-1.5 text-xs text-white/70"
      >
        <option value="">
          Todos os status
        </option>
        <option value="available">
          Disponiveis
        </option>
        <option value="exhausted">
          Esgotados
        </option>
        <option value="revoked">
          Revogados
        </option>
      </select>
      <span class="text-xs text-white/25">{{ filtered.length }} resultado(s)</span>
    </div>

    <!-- Table -->
    <div class="rounded-xl border border-white/[0.06] overflow-hidden">
      <table class="w-full text-xs">
        <thead>
          <tr class="border-b border-white/[0.06] text-left text-white/30 uppercase tracking-widest">
            <th class="px-4 py-3 font-semibold">
              Codigo
            </th>
            <th class="px-4 py-3 font-semibold hidden sm:table-cell">
              Usos
            </th>
            <th class="px-4 py-3 font-semibold hidden lg:table-cell">
              Usado por
            </th>
            <th class="px-4 py-3 font-semibold">
              Status
            </th>
            <th class="px-4 py-3 font-semibold hidden md:table-cell">
              Criado em
            </th>
            <th class="px-4 py-3 font-semibold text-right">
              Acoes
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="code in filtered"
            :key="code.id"
            class="border-b border-white/[0.04] hover:bg-white/[0.02] transition-colors"
          >
            <td class="px-4 py-3">
              <button
                class="font-mono text-white/70 hover:text-white transition-colors cursor-pointer"
                title="Copiar codigo"
                @click="copyToken(code.token)"
              >
                {{ code.token }}
              </button>
            </td>
            <td class="px-4 py-3 text-white/50 hidden sm:table-cell tabular-nums">
              {{ code.uses_count }}/{{ code.max_uses }}
            </td>
            <td class="px-4 py-3 hidden lg:table-cell">
              <div
                v-if="code.users.length"
                class="flex flex-col gap-0.5"
              >
                <span
                  v-for="u in code.users"
                  :key="u.id"
                  class="text-white/50 truncate max-w-[200px]"
                  :title="u.email"
                >
                  {{ u.name || u.email }}
                </span>
              </div>
              <span
                v-else
                class="text-white/15"
              >-</span>
            </td>
            <td class="px-4 py-3">
              <span
                v-if="code.revoked"
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-red-500/10 text-red-400"
              >
                Revogado
              </span>
              <span
                v-else-if="code.available"
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-green-500/10 text-green-400"
              >
                Disponivel
              </span>
              <span
                v-else
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-yellow-500/10 text-yellow-400"
              >
                Esgotado
              </span>
            </td>
            <td class="px-4 py-3 text-white/35 hidden md:table-cell">
              {{ formatDate(code.created_at) }}
            </td>
            <td class="px-4 py-3 text-right">
              <div class="flex items-center justify-end gap-2">
                <button
                  class="p-1.5 rounded-lg text-white/25 hover:text-white hover:bg-white/[0.05] transition-all"
                  title="Copiar"
                  @click="copyToken(code.token)"
                >
                  <UIcon
                    name="i-lucide-copy"
                    class="w-3.5 h-3.5"
                  />
                </button>
                <button
                  v-if="code.available"
                  class="p-1.5 rounded-lg text-white/25 hover:text-red-400 hover:bg-red-500/10 transition-all"
                  title="Revogar"
                  @click="confirmRevoke = code"
                >
                  <UIcon
                    name="i-lucide-ban"
                    class="w-3.5 h-3.5"
                  />
                </button>
              </div>
            </td>
          </tr>
          <tr v-if="!filtered?.length">
            <td
              colspan="6"
              class="px-4 py-8 text-center text-white/25"
            >
              Nenhum codigo encontrado
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Generate modal -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="showForm"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm"
          @click.self="showForm = false"
        >
          <div
            class="w-full max-w-sm rounded-2xl p-6 shadow-2xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <h2 class="text-sm font-bold text-white mb-4">
              Gerar codigos de convite
            </h2>
            <div class="space-y-4">
              <div>
                <label class="block text-[10px] font-bold tracking-widest uppercase text-white/30 mb-1.5">
                  Quantidade
                </label>
                <input
                  v-model.number="formQuantity"
                  type="number"
                  min="1"
                  max="50"
                  class="w-full bg-[#18181b] border border-white/[0.08] rounded-lg px-3 py-2 text-xs text-white placeholder-white/25 focus:outline-none focus:border-white/15"
                >
              </div>
              <div>
                <label class="block text-[10px] font-bold tracking-widest uppercase text-white/30 mb-1.5">
                  Usos por codigo
                </label>
                <input
                  v-model.number="formMaxUses"
                  type="number"
                  min="1"
                  max="100"
                  class="w-full bg-[#18181b] border border-white/[0.08] rounded-lg px-3 py-2 text-xs text-white placeholder-white/25 focus:outline-none focus:border-white/15"
                >
              </div>
            </div>
            <div class="flex items-center justify-end gap-3 mt-6">
              <button
                class="px-4 py-2 rounded-lg text-xs text-white/50 hover:text-white transition-colors"
                @click="showForm = false"
              >
                Cancelar
              </button>
              <button
                class="px-4 py-2 rounded-lg text-xs font-semibold bg-white text-black hover:bg-white/90 transition-all disabled:opacity-50"
                :disabled="creating"
                @click="generateCodes"
              >
                {{ creating ? 'Gerando...' : 'Gerar' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>

    <!-- Revoke confirmation modal -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="confirmRevoke"
          class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 backdrop-blur-sm"
          @click.self="confirmRevoke = null"
        >
          <div
            class="w-full max-w-sm rounded-2xl p-6 shadow-2xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <h2 class="text-sm font-bold text-white mb-2">
              Revogar codigo
            </h2>
            <p class="text-xs text-white/50 mb-1">
              Tem certeza que deseja revogar este codigo? A acao nao pode ser desfeita.
            </p>
            <p class="font-mono text-xs text-white/70 bg-white/[0.04] rounded-lg px-3 py-2 mb-4">
              {{ confirmRevoke.token }}
            </p>
            <div class="flex items-center justify-end gap-3">
              <button
                class="px-4 py-2 rounded-lg text-xs text-white/50 hover:text-white transition-colors"
                @click="confirmRevoke = null"
              >
                Cancelar
              </button>
              <button
                class="px-4 py-2 rounded-lg text-xs font-semibold bg-red-600 text-white hover:bg-red-500 transition-all disabled:opacity-50"
                :disabled="revoking"
                @click="revokeCode"
              >
                {{ revoking ? 'Revogando...' : 'Revogar' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>
  </div>
</template>
