<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'] })

const { $api } = useApi()

const { data: users } = await useAsyncData('admin-users', () =>
  $api<Array<{ hashid: string }>>('/v1/admin/users')
)

const { data: paths } = await useAsyncData('admin-paths', () =>
  $api<Array<{ hashid: string, status: string }>>('/v1/admin/learning_paths')
)

const { data: modules } = await useAsyncData('admin-modules', () =>
  $api<Array<{ hashid: string }>>('/v1/admin/course_modules')
)

const { data: lessons } = await useAsyncData('admin-lessons', () =>
  $api<Array<{ hashid: string, status: string }>>('/v1/admin/lessons')
)

const stats = computed(() => [
  { label: 'Usuários', value: users.value?.length || 0, to: '/admin/users' },
  { label: 'Trilhas', value: paths.value?.length || 0, to: '/admin/trilhas' },
  { label: 'Módulos', value: modules.value?.length || 0, to: '/admin/modulos' },
  { label: 'Aulas', value: lessons.value?.length || 0, to: '/admin/aulas' },
  { label: 'Publicadas', value: lessons.value?.filter(l => l.status === 'published').length || 0, to: '/admin/aulas' }
])
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <div class="flex items-center gap-4 mb-2">
        <h1 class="text-2xl font-bold tracking-tight text-white">
          Painel Admin
        </h1>
      </div>

      <nav class="flex gap-4 text-xs font-bold tracking-widest uppercase text-white/42 mb-8">
        <NuxtLink
          to="/admin"
          class="text-white"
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

      <USeparator class="mb-8" />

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
  </div>
</template>
