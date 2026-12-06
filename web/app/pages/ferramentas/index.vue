<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const tools = [
  {
    slug: 'ohmz',
    name: 'OhmZ',
    tagline: 'Network scanner de alta performance',
    description: 'Scanner de rede assíncrono e stateless escrito em Zig puro. Suporta TCP SYN, TCP Connect, UDP e service detection. Binário estático, zero dependências.',
    logo: '/logos/ohmz.png',
    tags: ['Zig 0.14', 'Linux / Windows / macOS', 'AGPL-3.0'],
    repo: 'https://github.com/effront/OhmZ',
    to: '/ferramentas/ohmz'
  },
  {
    slug: 'bullet-vpn',
    name: 'Bullet VPN',
    tagline: 'Client VPN self-hosted',
    description: 'Desktop VPN client para sua própria infraestrutura, perfis WireGuard e OpenVPN, SSH tunnel manager, kill switch e gerenciamento de conexões.',
    logo: '/logos/bullet-vpn.webp',
    tags: ['Rust + Tauri 2', 'React 19', 'Linux / Windows / macOS', 'AGPL-3.0'],
    repo: 'https://github.com/bulletdev/bullet-vpn',
    to: '/ferramentas/bullet-vpn'
  }
]
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-3xl mx-auto">
      <div class="flex items-center gap-3 mb-2">
        <UIcon
          name="i-lucide-terminal"
          class="w-6 h-6 text-white/50"
        />
        <h1 class="text-2xl font-bold tracking-tight text-white">
          Ferramentas
        </h1>
      </div>
      <p class="text-sm text-white/30 mb-10">
        Ferramentas de pentest desenvolvidas pela Effront.
      </p>

      <div class="flex flex-col gap-6">
        <NuxtLink
          v-for="tool in tools"
          :key="tool.slug"
          :to="tool.to"
          class="group block p-6 ef-card ef-card-line hover:border-white/[0.1] transition-colors"
        >
          <div class="flex items-start gap-4">
            <img
              :src="tool.logo"
              :alt="tool.name"
              class="w-16 h-16 object-contain shrink-0"
            >
            <div class="flex-1 min-w-0">
              <div class="flex items-center gap-3 mb-1">
                <p class="text-base font-bold text-white">{{ tool.name }}</p>
                <span class="text-xs text-white/20 group-hover:text-white/30 transition-colors">{{ tool.tagline }}</span>
              </div>
              <p class="text-sm text-white/40 leading-relaxed mb-4">{{ tool.description }}</p>
              <div class="flex items-center gap-2 flex-wrap">
                <span
                  v-for="tag in tool.tags"
                  :key="tag"
                  class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]"
                >
                  {{ tag }}
                </span>
              </div>
            </div>
            <UIcon
              name="i-lucide-chevron-right"
              class="w-4 h-4 text-white/15 group-hover:text-white/30 transition-colors shrink-0 mt-1"
            />
          </div>
        </NuxtLink>
      </div>
    </div>
  </div>
</template>
