<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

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

const { data: users, refresh } = await useAsyncData('admin-users-list', () => {
  const params = search.value ? `?q=${encodeURIComponent(search.value)}` : ''
  return $api<AdminUser[]>(`/v1/admin/users${params}`)
})

const roleColor: Record<string, string> = {
  admin: 'text-red-400',
  editor: 'text-yellow-400',
  student: 'text-blue-400'
}

async function doSearch() {
  await refresh()
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR')
}
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Usuários
      </h1>

      <nav class="flex gap-4 text-xs font-bold tracking-widest uppercase text-white/42 mb-8">
        <NuxtLink
          to="/admin"
          class="hover:text-white/60"
        >Dashboard</NuxtLink>
        <NuxtLink
          to="/admin/users"
          class="text-white"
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

      <form
        class="flex gap-3 mb-6"
        @submit.prevent="doSearch"
      >
        <UInput
          v-model="search"
          placeholder="Buscar por email..."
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
              v-for="u in users"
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
                  {{ u.confirmed ? 'Sim' : 'Nao' }}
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
        v-if="!users?.length"
        class="text-sm text-white/42 mt-4"
      >
        Nenhum usuario encontrado.
      </p>
    </div>
  </div>
</template>
