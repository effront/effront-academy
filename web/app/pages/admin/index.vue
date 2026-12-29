<script setup lang="ts">
import { useAsyncData } from '#app'

definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()

const { data: users } = useAsyncData('admin-users', () =>
  $api<Array<{ hashid: string }>>('/v1/admin/users'),
{ server: false }
)

const { data: paths } = useAsyncData('admin-paths', () =>
  $api<Array<{ hashid: string, status: string }>>('/v1/admin/learning_paths'),
{ server: false }
)

const { data: modules } = useAsyncData('admin-modules', () =>
  $api<Array<{ hashid: string }>>('/v1/admin/course_modules'),
{ server: false }
)

const { data: lessons } = useAsyncData('admin-lessons', () =>
  $api<Array<{ hashid: string, status: string }>>('/v1/admin/lessons'),
{ server: false }
)

const { data: inviteCodes } = useAsyncData('admin-invite-codes-count', () =>
  $api<Array<{ available: boolean }>>('/v1/admin/invite_codes'),
{ server: false }
)

const { data: waitlist } = useAsyncData('admin-waitlist-count', () =>
  $api<Array<{ status: string }>>('/v1/admin/waitlist_entries'),
{ server: false }
)

const stats = computed(() => [
  { label: 'Usuários', value: users.value?.length || 0, to: '/admin/users' },
  { label: 'Trilhas', value: paths.value?.length || 0, to: '/admin/trilhas' },
  { label: 'Módulos', value: modules.value?.length || 0, to: '/admin/modulos' },
  { label: 'Aulas', value: lessons.value?.length || 0, to: '/admin/aulas' },
  { label: 'Publicadas', value: lessons.value?.filter(l => l.status === 'published').length || 0, to: '/admin/aulas' },
  { label: 'Convites livres', value: inviteCodes.value?.filter(c => c.available).length || 0, to: '/admin/invite-codes' },
  { label: 'Fila de espera', value: waitlist.value?.filter(w => w.status === 'pending').length || 0, to: '/admin/lista-de-espera' }
])
</script>

<template>
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-6">
      Painel Admin
    </h1>

    <div class="grid gap-4 sm:grid-cols-3 lg:grid-cols-5">
      <NuxtLink
        v-for="stat in stats"
        :key="stat.label"
        :to="stat.to"
        class="block p-6 bg-white/[0.03] border border-white/[0.08] rounded-md hover:border-white/20 transition-colors"
      >
        <p class="text-3xl font-extrabold tracking-tight text-white tabular-nums">
          {{ stat.value }}
        </p>
        <p class="text-[10.5px] font-bold tracking-widest uppercase text-white/42 mt-1">
          {{ stat.label }}
        </p>
      </NuxtLink>
    </div>
  </div>
</template>
