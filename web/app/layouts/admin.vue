<script setup lang="ts">
const route = useRoute()

const navLinks = [
  { to: '/admin', label: 'Dashboard', exact: true },
  { to: '/admin/users', label: 'Users' },
  { to: '/admin/trilhas', label: 'Trilhas' },
  { to: '/admin/modulos', label: 'Módulos' },
  { to: '/admin/aulas', label: 'Aulas' },
  { to: '/admin/content', label: 'Conteúdo' },
  { to: '/admin/imports', label: 'Imports' },
  { to: '/admin/packs', label: 'Packs' },
  { to: '/admin/entitlements', label: 'Entitlements' },
  { to: '/admin/lab-templates', label: 'Lab Templates' },
  { to: '/admin/lab-sessions', label: 'Lab Sessions' },
  { to: '/admin/certificacoes', label: 'Certificações' },
  { to: '/admin/exames', label: 'Exames' },
  { to: '/admin/vouchers', label: 'Vouchers' },
  { to: '/admin/estatisticas', label: 'Estatísticas' },
  { to: '/admin/invite-codes', label: 'Convites' },
  { to: '/admin/lista-de-espera', label: 'Lista de Espera' }
]

function isActive(link: { to: string, exact?: boolean }) {
  if (link.exact) return route.path === link.to
  return route.path === link.to || route.path.startsWith(link.to + '/')
}
</script>

<template>
  <div class="py-12 px-6">
    <div class="max-w-6xl mx-auto">
      <nav
        class="flex flex-wrap gap-x-4 gap-y-2 text-xs font-bold tracking-widest uppercase text-white/42 mb-8"
        aria-label="Navegação admin"
      >
        <NuxtLink
          v-for="link in navLinks"
          :key="link.to"
          :to="link.to"
          :class="isActive(link) ? 'text-white' : 'hover:text-white/60'"
        >
          {{ link.label }}
        </NuxtLink>
      </nav>

      <USeparator class="mb-8" />

      <slot />
    </div>
  </div>
</template>
