<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

interface Tool {
  slug: string
  name: string
  tagline: string
  description: string
  logo: string
  logoClass: string
  tags: string[]
  repo: string
  to: string
  minTier?: 'complete'
}

const { user } = useAuth()

const TIER_RANK = new Map<string, number>([['free', 0], ['essential', 1], ['complete', 2]])

function tierRank(tier: string | undefined): number {
  return TIER_RANK.get(tier ?? 'free') ?? 0
}

const tools: Tool[] = [
  {
    slug: 'ohmz',
    name: 'OhmZ',
    tagline: 'Network scanner de alta performance',
    description: 'Scanner de rede assíncrono e stateless escrito em Zig puro. Suporta TCP SYN, TCP Connect, UDP e service detection. Binário estático, zero dependências.',
    logo: '/logos/ohmz.webp',
    logoClass: 'w-24 h-24',
    tags: ['Zig 0.14', 'Linux / Windows / macOS', 'AGPL-3.0'],
    repo: 'https://github.com/effront/OhmZ',
    to: '/ferramentas/ohmz'
  },
  {
    slug: 'zatchbuster',
    name: 'ZatchBuster',
    tagline: 'Fuzzer web, DNS e VHost ultra-rápido',
    description: 'Fuzzer de conteúdo e subdomínios assíncrono escrito em Zig puro. Modos dir, vhost, dns e fuzz, engine io_uring com Keep-Alive, wordlists via mmap zero-copy e calibração automática de Soft-404. Binário estático, zero dependências.',
    logo: '/logos/zatchbuster.webp',
    logoClass: 'w-48 h-24',
    tags: ['Zig 0.14', 'Linux / Windows / macOS', 'AGPL-3.0'],
    repo: 'https://github.com/effront/ZatchBuster',
    to: '/ferramentas/zatchbuster'
  },
  {
    slug: 'bullet-vpn',
    name: 'Bullet VPN',
    tagline: 'Client VPN self-hosted',
    description: 'Desktop VPN client para sua própria infraestrutura, perfis WireGuard e OpenVPN, SSH tunnel manager, kill switch e gerenciamento de conexões.',
    logo: '/logos/bullet-vpn.webp',
    logoClass: 'w-24 h-24',
    tags: ['Rust + Tauri 2', 'React 19', 'Linux / Windows / macOS', 'AGPL-3.0'],
    repo: 'https://github.com/bulletdev/bullet-vpn',
    to: '/ferramentas/bullet-vpn'
  },
  {
    slug: 'anarcry',
    name: 'AnarCry',
    tagline: 'Scanner de segurança para bug bounty',
    description: 'Scanner de segurança para bug bounty em Java. 44 módulos de ataque com execução paralela, scoring CVSS v3.1 automático, base de conhecimento com 282 CVEs e 2329 payloads, detecção de WAF, infra OAST para blind detection e export para HackerOne/Bugcrowd. GUI Swing, TUI e API client embutido.',
    logo: '/logos/anarcry.webp',
    logoClass: 'w-32 h-32',
    tags: ['Java 27', 'Linux / Windows / macOS', 'AGPL-3.0'],
    repo: 'https://github.com/effront/anarcry',
    to: '/ferramentas/anarcry',
    minTier: 'complete'
  }
]

const visibleTools = computed(() =>
  tools.filter(t => !t.minTier || tierRank(user.value?.tier) >= tierRank(t.minTier))
)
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

      <div class="flex flex-col gap-2">
        <NuxtLink
          v-for="tool in visibleTools"
          :key="tool.slug"
          :to="tool.to"
          class="group block p-4 rounded-xl hover:bg-white/[0.02] transition-colors"
        >
          <div class="flex items-start gap-5">
            <img
              :src="tool.logo"
              :alt="tool.name"
              class="object-contain shrink-0"
              :class="tool.logoClass"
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
