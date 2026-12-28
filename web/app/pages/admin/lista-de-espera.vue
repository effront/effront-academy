<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()
const toast = useToast()

interface WaitlistEntry {
  id: string
  email: string
  source: string | null
  experience_level: string | null
  status: 'pending' | 'invited' | 'rejected'
  invite_token: string | null
  invited_at: string | null
  consent_at: string | null
  created_at: string
}

const { data: entries, refresh } = useAsyncData('admin-waitlist', () =>
  $api<WaitlistEntry[]>('/v1/admin/waitlist_entries'),
{ server: false }
)

const statusFilter = ref('')

const filtered = computed(() => {
  const list = entries.value || []
  if (!statusFilter.value) return list
  return list.filter(e => e.status === statusFilter.value)
})

const stats = computed(() => {
  const all = entries.value || []
  return {
    total: all.length,
    pending: all.filter(e => e.status === 'pending').length,
    invited: all.filter(e => e.status === 'invited').length,
    rejected: all.filter(e => e.status === 'rejected').length
  }
})

const sourceLabels = new Map<string, string>([
  ['google', 'Google'], ['youtube', 'YouTube'], ['instagram', 'Instagram'], ['tiktok', 'TikTok'],
  ['linkedin', 'LinkedIn'], ['amigo', 'Indicação'], ['evento', 'Evento'], ['outro', 'Outro']
])
const levelLabels = new Map<string, string>([
  ['iniciante', 'Iniciante'], ['intermediario', 'Intermediário'], ['avancado', 'Avançado']
])
function sourceLabel(s: string | null) {
  return s ? (sourceLabels.get(s) ?? s) : '-'
}
function levelLabel(l: string | null) {
  return l ? (levelLabels.get(l) ?? l) : '-'
}

const busyId = ref<string | null>(null)

async function invite(entry: WaitlistEntry) {
  busyId.value = entry.id
  try {
    await $api(`/v1/admin/waitlist_entries/${entry.id}/invite`, { method: 'POST' })
    toast.add({ title: 'Convite gerado', color: 'success' })
    refresh()
  } catch {
    toast.add({ title: 'Erro ao gerar convite', color: 'error' })
  } finally {
    busyId.value = null
  }
}

async function reject(entry: WaitlistEntry) {
  busyId.value = entry.id
  try {
    await $api(`/v1/admin/waitlist_entries/${entry.id}/reject`, { method: 'POST' })
    toast.add({ title: 'Entrada rejeitada', color: 'success' })
    refresh()
  } catch {
    toast.add({ title: 'Erro ao rejeitar', color: 'error' })
  } finally {
    busyId.value = null
  }
}

function copyToken(token: string) {
  navigator.clipboard.writeText(token)
  toast.add({ title: 'Convite copiado', color: 'success' })
}

function copyInviteLink(token: string) {
  const url = `${window.location.origin}/register?code=${token}`
  navigator.clipboard.writeText(url)
  toast.add({ title: 'Link de convite copiado', color: 'success' })
}

function formatDate(iso: string | null) {
  if (!iso) return '-'
  return new Date(iso).toLocaleDateString('pt-BR', {
    day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit'
  })
}
</script>

<template>
  <div>
    <div class="flex items-center justify-between mb-6">
      <div>
        <h1 class="text-xl font-bold text-white">
          Lista de Espera
        </h1>
        <p class="text-xs text-white/35 mt-1">
          Leads que chegaram sem convite. Gere um convite para liberar o acesso.
        </p>
      </div>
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
        <p class="text-[10px] font-bold tracking-widest uppercase text-yellow-400/60 mb-1">
          Pendentes
        </p>
        <p class="text-2xl font-bold text-yellow-400 tabular-nums">
          {{ stats.pending }}
        </p>
      </div>
      <div class="rounded-xl p-4 border border-white/[0.06] bg-white/[0.02]">
        <p class="text-[10px] font-bold tracking-widest uppercase text-green-400/60 mb-1">
          Convidados
        </p>
        <p class="text-2xl font-bold text-green-400 tabular-nums">
          {{ stats.invited }}
        </p>
      </div>
      <div class="rounded-xl p-4 border border-white/[0.06] bg-white/[0.02]">
        <p class="text-[10px] font-bold tracking-widest uppercase text-red-400/60 mb-1">
          Rejeitados
        </p>
        <p class="text-2xl font-bold text-red-400 tabular-nums">
          {{ stats.rejected }}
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
        <option value="pending">
          Pendentes
        </option>
        <option value="invited">
          Convidados
        </option>
        <option value="rejected">
          Rejeitados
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
              Email
            </th>
            <th class="px-4 py-3 font-semibold hidden sm:table-cell">
              Origem
            </th>
            <th class="px-4 py-3 font-semibold hidden lg:table-cell">
              Nível
            </th>
            <th class="px-4 py-3 font-semibold">
              Status
            </th>
            <th class="px-4 py-3 font-semibold hidden md:table-cell">
              Entrou em
            </th>
            <th class="px-4 py-3 font-semibold text-right">
              Ações
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="entry in filtered"
            :key="entry.id"
            class="border-b border-white/[0.04] hover:bg-white/[0.02] transition-colors"
          >
            <td class="px-4 py-3 text-white/70 truncate max-w-[220px]">
              {{ entry.email }}
            </td>
            <td class="px-4 py-3 text-white/50 hidden sm:table-cell">
              {{ sourceLabel(entry.source) }}
            </td>
            <td class="px-4 py-3 text-white/50 hidden lg:table-cell">
              {{ levelLabel(entry.experience_level) }}
            </td>
            <td class="px-4 py-3">
              <span
                v-if="entry.status === 'pending'"
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-yellow-500/10 text-yellow-400"
              >
                Pendente
              </span>
              <span
                v-else-if="entry.status === 'invited'"
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-green-500/10 text-green-400"
              >
                Convidado
              </span>
              <span
                v-else
                class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold bg-red-500/10 text-red-400"
              >
                Rejeitado
              </span>
            </td>
            <td class="px-4 py-3 text-white/40 hidden md:table-cell whitespace-nowrap">
              {{ formatDate(entry.created_at) }}
            </td>
            <td class="px-4 py-3">
              <div class="flex items-center justify-end gap-2">
                <template v-if="entry.status === 'invited' && entry.invite_token">
                  <button
                    class="font-mono text-white/60 hover:text-white transition-colors"
                    title="Copiar código de convite"
                    @click="copyToken(entry.invite_token)"
                  >
                    {{ entry.invite_token }}
                  </button>
                  <button
                    class="px-2 py-1 rounded-md text-[10px] font-semibold bg-white/[0.06] text-white/70 hover:bg-white/[0.1] transition-all"
                    title="Copiar link pronto de cadastro"
                    @click="copyInviteLink(entry.invite_token)"
                  >
                    Link
                  </button>
                </template>
                <template v-else-if="entry.status === 'pending'">
                  <button
                    :disabled="busyId === entry.id"
                    class="px-3 py-1 rounded-md text-[10px] font-semibold bg-white text-black hover:bg-white/90 transition-all disabled:opacity-50"
                    @click="invite(entry)"
                  >
                    Gerar convite
                  </button>
                  <button
                    :disabled="busyId === entry.id"
                    class="px-3 py-1 rounded-md text-[10px] font-semibold bg-white/[0.06] text-white/60 hover:bg-red-500/10 hover:text-red-400 transition-all disabled:opacity-50"
                    @click="reject(entry)"
                  >
                    Rejeitar
                  </button>
                </template>
                <span
                  v-else
                  class="text-white/15"
                >-</span>
              </div>
            </td>
          </tr>
          <tr v-if="!filtered.length">
            <td
              colspan="6"
              class="px-4 py-10 text-center text-white/25"
            >
              Nenhuma entrada por aqui ainda.
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
