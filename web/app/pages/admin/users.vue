<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()

interface AdminUser {
  hashid: string
  email: string
  name: string
  role: string
  confirmed: boolean
  created_at: string
}

const search = ref('')
const page = ref(1)
const perPage = 25

const { data: users, refresh } = useAsyncData('admin-users-list', () => {
  const params = search.value ? `?q=${encodeURIComponent(search.value)}` : ''
  return $api<AdminUser[]>(`/v1/admin/users${params}`)
},
{ server: false }
)

const totalPages = computed(() => Math.ceil((users.value?.length || 0) / perPage))

const paginatedUsers = computed(() => {
  const list = users.value || []
  const start = (page.value - 1) * perPage
  return list.slice(start, start + perPage)
})

const roleColor: Record<string, string> = {
  admin: 'text-red-400',
  editor: 'text-yellow-400',
  student: 'text-blue-400'
}

async function doSearch() {
  page.value = 1
  await refresh()
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR')
}
</script>

<template>
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-6">
      Usuários
    </h1>

    <form
      class="flex gap-3 mb-6"
      @submit.prevent="doSearch"
    >
      <UInput
        v-model="search"
        placeholder="Buscar por email..."
        aria-label="Buscar usuário por email"
        size="sm"
        class="max-w-xs"
      />
      <UButton
        type="submit"
        label="Buscar"
        color="neutral"
        variant="outline"
        size="sm"
      />
    </form>

    <div class="overflow-x-auto">
      <table class="w-full text-sm">
        <thead>
          <tr class="border-b-2 border-[#27272a]">
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Nome
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Email
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Role
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Confirmado
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Criado em
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="u in paginatedUsers"
            :key="u.hashid"
            class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors"
          >
            <td class="p-3 text-white">
              {{ u.name }}
            </td>
            <td class="p-3 text-neutral-400">
              {{ u.email }}
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase"
                :class="roleColor[u.role] || 'text-white/45'"
              >
                {{ u.role }}
              </span>
            </td>
            <td class="p-3">
              <span
                :class="u.confirmed ? 'text-green-400' : 'text-red-400'"
                class="text-[10.5px] font-bold tracking-widest uppercase"
              >
                {{ u.confirmed ? 'Sim' : 'Não' }}
              </span>
            </td>
            <td class="p-3 text-neutral-500 tabular-nums">
              {{ formatDate(u.created_at) }}
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-if="!paginatedUsers.length"
      class="text-sm text-white/42 mt-4"
    >
      Nenhum usuário encontrado.
    </p>

    <!-- Paginação -->
    <div
      v-if="totalPages > 1"
      class="flex items-center justify-between mt-6"
    >
      <p class="text-xs text-white/42 tabular-nums">
        Página {{ page }} de {{ totalPages }} ({{ users?.length || 0 }} usuários)
      </p>
      <div class="flex gap-2">
        <UButton
          label="Anterior"
          color="neutral"
          variant="ghost"
          size="xs"
          :disabled="page <= 1"
          @click="page--"
        />
        <UButton
          label="Próxima"
          color="neutral"
          variant="ghost"
          size="xs"
          :disabled="page >= totalPages"
          @click="page++"
        />
      </div>
    </div>
  </div>
</template>
