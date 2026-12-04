<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()

interface ImportRun {
  id: string
  git_sha: string
  status: string
  log: string | null
  created_at: string
  updated_at: string
}

const gitSha = ref('')
const importing = ref(false)
const viewingRun = ref<ImportRun | null>(null)
const loadingDetail = ref(false)

const { data: runs, refresh } = await useAsyncData('admin-imports', () =>
  $api<ImportRun[]>('/v1/admin/import_runs')
)

const statusColor: Record<string, string> = {
  completed: 'text-green-400',
  pending: 'text-yellow-400',
  running: 'text-blue-400',
  failed: 'text-red-400'
}

async function triggerImport() {
  if (!gitSha.value.trim()) return
  importing.value = true
  try {
    await $api('/v1/admin/import_runs', {
      method: 'POST',
      body: { git_sha: gitSha.value.trim() }
    })
    gitSha.value = ''
    await refresh()
  } finally {
    importing.value = false
  }
}

async function viewDetail(run: ImportRun) {
  loadingDetail.value = true
  try {
    const detail = await $api<ImportRun>(`/v1/admin/import_runs/${run.id}`)
    viewingRun.value = detail
  } finally {
    loadingDetail.value = false
  }
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleString('pt-BR')
}

function duration(run: ImportRun) {
  const start = new Date(run.created_at).getTime()
  const end = new Date(run.updated_at).getTime()
  const diff = Math.round((end - start) / 1000)
  if (diff < 60) return `${diff}s`
  return `${Math.floor(diff / 60)}m ${diff % 60}s`
}
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Imports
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
          to="/admin/imports"
          class="text-white"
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

      <form
        class="flex gap-3 mb-8"
        @submit.prevent="triggerImport"
      >
        <UInput
          v-model="gitSha"
          placeholder="Git SHA do commit..."
          size="sm"
          class="max-w-xs font-mono"
        />
        <UButton
          type="submit"
          label="Importar"
          color="neutral"
          variant="outline"
          size="sm"
          :loading="importing"
        />
        <UButton
          label="Atualizar"
          color="neutral"
          variant="ghost"
          size="sm"
          @click="refresh()"
        />
      </form>

      <p class="text-xs text-white/42 mb-4 tabular-nums">
        {{ runs?.length || 0 }} imports registrados
      </p>

      <div class="overflow-x-auto">
        <table class="w-full text-sm">
          <thead>
            <tr class="border-b-2 border-[#27272a]">
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                ID
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                SHA
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Status
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Duração
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Criado
              </th>
              <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
                Ações
              </th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="run in runs"
              :key="run.id"
              class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
            >
              <td class="p-3 text-neutral-500 font-mono text-xs">
                {{ run.id }}
              </td>
              <td class="p-3 text-neutral-400 font-mono text-xs">
                {{ run.git_sha?.slice(0, 8) || '-' }}
              </td>
              <td class="p-3">
                <span
                  class="text-[10.5px] font-bold tracking-widest uppercase"
                  :class="statusColor[run.status] || 'text-white/45'"
                >
                  {{ run.status }}
                </span>
              </td>
              <td class="p-3 text-neutral-500 tabular-nums text-xs">
                {{ duration(run) }}
              </td>
              <td class="p-3 text-neutral-500 tabular-nums text-xs">
                {{ formatDate(run.created_at) }}
              </td>
              <td class="p-3">
                <UButton
                  label="Detalhes"
                  size="xs"
                  color="neutral"
                  variant="ghost"
                  @click="viewDetail(run)"
                />
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <p
        v-if="!runs?.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhum import realizado.
      </p>
    </div>

    <!-- Detail overlay -->
    <div
      v-if="viewingRun"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/70"
      @click.self="viewingRun = null"
    >
      <div class="bg-white/[0.03] border border-white/[0.08] rounded-lg p-6 w-full max-w-2xl mx-4 max-h-[85vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h2 class="text-lg font-bold text-white">
            Import #{{ viewingRun.id }}
          </h2>
          <UButton
            label="Fechar"
            color="neutral"
            variant="ghost"
            size="xs"
            @click="viewingRun = null"
          />
        </div>

        <div class="space-y-3 mb-6">
          <div class="flex gap-6">
            <div>
              <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-1">
                Status
              </p>
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase"
                :class="statusColor[viewingRun.status] || 'text-white/45'"
              >
                {{ viewingRun.status }}
              </span>
            </div>
            <div>
              <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-1">
                Git SHA
              </p>
              <span class="text-sm text-neutral-400 font-mono">{{ viewingRun.git_sha }}</span>
            </div>
            <div>
              <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-1">
                Duração
              </p>
              <span class="text-sm text-neutral-400 tabular-nums">{{ duration(viewingRun) }}</span>
            </div>
          </div>
          <div class="flex gap-6">
            <div>
              <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-1">
                Criado
              </p>
              <span class="text-sm text-neutral-500 tabular-nums">{{ formatDate(viewingRun.created_at) }}</span>
            </div>
            <div>
              <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-1">
                Atualizado
              </p>
              <span class="text-sm text-neutral-500 tabular-nums">{{ formatDate(viewingRun.updated_at) }}</span>
            </div>
          </div>
        </div>

        <div>
          <p class="text-xs font-bold tracking-widest uppercase text-white/42 mb-2">
            Log
          </p>
          <pre
            v-if="viewingRun.log"
            class="text-xs text-neutral-400 bg-black/50 rounded p-4 overflow-x-auto font-mono whitespace-pre-wrap max-h-[400px] overflow-y-auto"
          >{{ viewingRun.log }}</pre>
          <p
            v-else
            class="text-sm text-white/42"
          >
            Nenhum log disponível.
          </p>
        </div>
      </div>
    </div>
  </div>
</template>
