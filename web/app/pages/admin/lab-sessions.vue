<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()
const toast = useToast()

interface LabSession {
  id: string
  user: { id: string, name: string, email: string }
  template: { id: string, name: string } | null
  target_ip: string | null
  status: string
  started_at: string
  expires_at: string
  server_region: string | null
}

const statusFilter = ref('')

const { data: sessions, refresh } = await useAsyncData('admin-lab-sessions', () =>
  $api<LabSession[]>('/v1/admin/lab_sessions')
)

const filtered = computed(() => {
  let list = sessions.value || []
  if (statusFilter.value) {
    list = list.filter(s => s.status === statusFilter.value)
  }
  return list
})

const statusColor: Record<string, string> = {
  running: 'text-green-400',
  provisioning: 'text-yellow-400',
  expired: 'text-orange-400',
  terminated: 'text-neutral-500',
  failed: 'text-red-400'
}

const confirmTerminate = ref<LabSession | null>(null)
const terminating = ref(false)

async function doTerminate() {
  if (!confirmTerminate.value) return
  terminating.value = true
  try {
    await $api(`/v1/admin/lab_sessions/${confirmTerminate.value.id}`, { method: 'DELETE' })
    toast.add({ title: 'Sessao encerrada', color: 'neutral' })
    confirmTerminate.value = null
    await refresh()
  } catch {
    toast.add({ title: 'Erro ao encerrar sessão', color: 'error' })
  } finally {
    terminating.value = false
  }
}

function timeAgo(dateStr: string): string {
  const diff = Date.now() - new Date(dateStr).getTime()
  const mins = Math.floor(diff / 60000)
  if (mins < 60) return `${mins}min atrás`
  const hours = Math.floor(mins / 60)
  if (hours < 24) return `${hours}h atrás`
  return `${Math.floor(hours / 24)}d atrás`
}

function timeRemaining(dateStr: string): string {
  const diff = new Date(dateStr).getTime() - Date.now()
  if (diff <= 0) return 'expirado'
  const mins = Math.floor(diff / 60000)
  if (mins < 60) return `${mins}min`
  return `${Math.floor(mins / 60)}h ${mins % 60}min`
}

let refreshTimer: ReturnType<typeof setInterval> | null = null
onMounted(() => {
  refreshTimer = setInterval(() => refresh(), 30000)
})
onUnmounted(() => {
  if (refreshTimer) clearInterval(refreshTimer)
})
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Lab Sessions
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
          class="hover:text-white/60"
        >Lab Templates</NuxtLink>
        <NuxtLink
          to="/admin/lab-sessions"
          class="text-white"
        >Lab Sessions</NuxtLink>
      </nav>

      <USeparator class="mb-6" />

      <div class="flex items-center justify-between mb-6 gap-4 flex-wrap">
        <div class="flex items-center gap-3">
          <p class="text-xs text-white/42 tabular-nums">
            {{ filtered.length }} sessoes
          </p>
          <select
            v-model="statusFilter"
            class="bg-white/[0.03] border border-[#27272a] rounded-md px-2 py-1 text-xs text-white focus:outline-none"
          >
            <option value="">
              Todos
            </option>
            <option value="running">
              Running
            </option>
            <option value="provisioning">
              Provisioning
            </option>
            <option value="expired">
              Expired
            </option>
            <option value="terminated">
              Terminated
            </option>
            <option value="failed">
              Failed
            </option>
          </select>
          <span class="text-[10px] text-white/20">Auto-refresh 30s</span>
        </div>
        <UButton
          label="Atualizar"
          color="neutral"
          variant="ghost"
          size="xs"
          @click="refresh()"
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
                Template
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Target IP
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Status
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Iniciou
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Restante
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Acoes
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="s in filtered"
              :key="s.id"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3">
                <p class="text-white font-medium text-sm">
                  {{ s.user.name }}
                </p>
                <p class="text-neutral-500 text-xs font-mono">
                  {{ s.user.email }}
                </p>
              </td>
              <td class="p-3 text-neutral-400 text-xs">
                {{ s.template?.name || '-' }}
              </td>
              <td class="p-3 text-white font-mono text-xs">
                {{ s.target_ip || '-' }}
              </td>
              <td class="p-3">
                <div class="flex items-center gap-1.5">
                  <div
                    v-if="s.status === 'running'"
                    class="w-1.5 h-1.5 rounded-full bg-green-400 animate-pulse"
                  />
                  <span
                    class="text-[10.5px] font-bold tracking-widest uppercase"
                    :class="statusColor[s.status] || 'text-white/45'"
                  >{{ s.status }}</span>
                </div>
              </td>
              <td class="p-3 text-neutral-500 text-xs tabular-nums">
                {{ timeAgo(s.started_at) }}
              </td>
              <td
                class="p-3 text-xs tabular-nums"
                :class="s.status === 'running' ? 'text-white/60' : 'text-neutral-500'"
              >
                {{ s.status === 'running' || s.status === 'provisioning' ? timeRemaining(s.expires_at) : '-' }}
              </td>
              <td class="p-3">
                <UButton
                  v-if="s.status === 'running' || s.status === 'provisioning'"
                  label="Encerrar"
                  size="xs"
                  color="error"
                  variant="ghost"
                  @click="confirmTerminate = s"
                />
                <span
                  v-else
                  class="text-xs text-neutral-600"
                >-</span>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!filtered.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhuma sessão encontrada.
      </p>
    </div>

    <!-- Terminate confirmation -->
    <div
      v-if="confirmTerminate"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="confirmTerminate = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-sm mx-4">
        <h2 class="text-lg font-bold text-white mb-2">
          Encerrar sessão
        </h2>
        <p class="text-sm text-neutral-400 mb-6">
          Encerrar lab de <span class="text-white font-medium">{{ confirmTerminate.user.name }}</span>
          (<span class="font-mono text-xs">{{ confirmTerminate.target_ip }}</span>)?
          O container sera destruido.
        </p>
        <div class="flex justify-end gap-3">
          <UButton
            label="Cancelar"
            color="neutral"
            variant="ghost"
            size="sm"
            @click="confirmTerminate = null"
          />
          <UButton
            label="Encerrar"
            color="error"
            variant="outline"
            size="sm"
            :loading="terminating"
            @click="doTerminate"
          />
        </div>
      </div>
    </div>
  </div>
</template>
