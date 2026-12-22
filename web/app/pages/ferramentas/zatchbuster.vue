<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const modes = [
  { flag: 'dir', name: 'Directory', desc: 'Busting de diretórios e arquivos com listas de extensão' },
  { flag: '-r', name: 'Recursive', desc: 'Auto-enfileira diretórios descobertos até profundidade N' },
  { flag: 'vhost', name: 'VHost', desc: 'Descoberta de Virtual Hosts via mutação do header Host' },
  { flag: 'fuzz', name: 'Fuzz', desc: 'Keyword FUZZ genérico na URL, headers ou body' },
  { flag: 'dns', name: 'DNS', desc: 'Engine UDP raw (RFC 1035), sem getaddrinfo' }
]

const records = ['A', 'AAAA', 'CNAME', 'TXT']

const extractors = [
  'http-title', 'js-endpoints', 'secret-scanner',
  'tech-fingerprint', 'openapi-detect', 'redirect-track'
]

const filters = [
  { name: 'Match status', flag: '-mc' },
  { name: 'Filter status', flag: '-fc' },
  { name: 'Match size', flag: '-ms' },
  { name: 'Filter size', flag: '-fs' },
  { name: 'Words', flag: '-mw' },
  { name: 'Lines', flag: '-ml' }
]

interface GhAsset {
  name: string
  browser_download_url: string
}

interface GhRelease {
  tag_name: string
  assets: GhAsset[]
}

const { $api } = useApi()

const { data: release } = useAsyncData('zatchbuster-release', () =>
  $api<GhRelease>('/v1/tools/zatchbuster/release'),
{ default: () => null }
)

const version = computed(() => release.value?.tag_name ?? '')

function findAsset(suffix: string): string {
  const asset = release.value?.assets.find(a => a.name.endsWith(suffix))
  return asset?.browser_download_url ?? ''
}

const downloads = computed(() => [
  {
    os: 'Linux',
    icon: 'i-lucide-terminal',
    files: [
      { label: '.tar.gz (x86_64)', url: findAsset('-linux-x86_64.tar.gz') },
      { label: '.tar.gz (aarch64)', url: findAsset('-linux-aarch64.tar.gz') },
      { label: '.deb (amd64)', url: findAsset('_amd64.deb') },
      { label: '.deb (arm64)', url: findAsset('_arm64.deb') }
    ].filter(f => f.url)
  }
])
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-3xl mx-auto">
      <div class="mb-3">
        <h1 class="sr-only">
          ZatchBuster
        </h1>
        <img
          src="/logos/zatchbuster.webp"
          alt="ZatchBuster"
          class="h-16 w-auto object-contain"
        >
      </div>
      <p class="text-sm text-white/30 mb-6">
        Fuzzer web, DNS e VHost de alta vazão, escrito em Zig.
      </p>

      <div class="flex items-center gap-3 mb-10">
        <a
          href="https://github.com/effront/ZatchBuster"
          target="_blank"
          class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-white/[0.06] hover:bg-white/[0.1] text-white/60 hover:text-white font-bold text-xs border border-white/[0.08] hover:border-white/[0.1] transition-all"
        >
          <UIcon
            name="i-lucide-github"
            class="w-4 h-4"
          />
          GitHub
        </a>
        <a
          href="https://github.com/effront/ZatchBuster/releases"
          target="_blank"
          class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-white/[0.06] hover:bg-white/[0.1] text-white/60 hover:text-white font-bold text-xs border border-white/[0.08] hover:border-white/[0.1] transition-all"
        >
          <UIcon
            name="i-lucide-download"
            class="w-4 h-4"
          />
          Releases
        </a>
      </div>

      <!-- Specs -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Specs
        </p>
        <div class="grid grid-cols-2 gap-3">
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Speed
            </p>
            <p class="text-sm text-white/60">
              80K+ rps (HTTP Keep-Alive), 150K+ qps (DNS UDP / io_uring)
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Memory
            </p>
            <p class="text-sm text-white/60">
              &lt; 30MB RSS em wordlists de 10M+ linhas (mmap zero-copy)
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Binary
            </p>
            <p class="text-sm text-white/60">
              &lt; 5MB estático, sem libc, sem OpenSSL
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Calibração
            </p>
            <p class="text-sm text-white/60">
              Soft-404 e wildcard DNS filtrados automaticamente
            </p>
          </div>
        </div>
        <div class="flex items-center gap-2 flex-wrap mt-4">
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Zig 0.14</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Linux / Windows / macOS</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">AGPL-3.0</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Zero deps</span>
        </div>
      </div>

      <!-- Downloads -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <div class="flex items-center justify-between mb-4">
          <p class="text-xs font-bold tracking-widest uppercase text-white/30">
            Downloads
          </p>
          <span class="text-[10px] font-mono text-white/20">{{ version }}</span>
        </div>
        <div class="grid sm:grid-cols-3 gap-4">
          <div
            v-for="d in downloads"
            :key="d.os"
            class="p-4 border border-white/[0.08] rounded-lg"
          >
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                :name="d.icon"
                class="w-4 h-4 text-white/40"
              />
              <p class="text-sm font-bold text-white">
                {{ d.os }}
              </p>
            </div>
            <div class="flex flex-col gap-2">
              <a
                v-for="f in d.files"
                :key="f.label"
                :href="f.url"
                target="_blank"
                class="inline-flex items-center gap-2 text-xs text-white/40 hover:text-white/70 px-3 py-2 rounded bg-white/[0.03] hover:bg-white/[0.06] border border-white/[0.08] hover:border-white/[0.1] transition-all"
              >
                <UIcon
                  name="i-lucide-download"
                  class="w-3.5 h-3.5"
                />
                {{ f.label }}
              </a>
            </div>
          </div>
        </div>
      </div>

      <!-- Install -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Instalação
        </p>
        <div class="flex flex-col gap-3">
          <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
            <span class="text-white/25">$</span> curl -sSL https://raw.githubusercontent.com/effront/ZatchBuster/main/install.sh | sh
          </div>
          <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
            <span class="text-white/25">$</span> brew tap effront/tap && brew install zb
          </div>
          <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
            <span class="text-white/25">$</span> docker run --rm ghcr.io/effront/zatchbuster dir -u https://target.com -w wordlist.txt
          </div>
        </div>
      </div>

      <!-- Modes -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Modos de fuzzing
        </p>
        <div class="flex flex-col gap-1">
          <div
            v-for="m in modes"
            :key="m.flag"
            class="flex items-center gap-3 p-2 rounded-lg hover:bg-white/[0.02] transition-colors"
          >
            <code class="text-xs font-mono text-white/50 w-14 shrink-0">{{ m.flag }}</code>
            <span class="text-sm font-bold text-white/70 w-24 shrink-0">{{ m.name }}</span>
            <span class="text-xs text-white/35">{{ m.desc }}</span>
          </div>
        </div>
      </div>

      <!-- DNS engine -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          DNS Engine (raw UDP)
        </p>
        <p class="text-sm text-white/40 mb-3">
          Resolução nativa sem getaddrinfo, round-robin entre pools de resolvers e supressão de wildcard DNS.
        </p>
        <div class="flex flex-wrap gap-2">
          <span
            v-for="rec in records"
            :key="rec"
            class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/35 border border-white/[0.08]"
          >
            {{ rec }}
          </span>
        </div>
      </div>

      <!-- Extractors -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Extractors comptime (-sC)
        </p>
        <p class="text-sm text-white/40 mb-3">
          Análise de resposta inline, zero-cost dispatch.
        </p>
        <div class="flex flex-wrap gap-2">
          <code
            v-for="ext in extractors"
            :key="ext"
            class="text-[10px] font-mono px-2 py-1 rounded bg-white/[0.03] text-white/40 border border-white/[0.08]"
          >
            {{ ext }}
          </code>
        </div>
      </div>

      <!-- Matchers / Filters -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Matchers / Filters
        </p>
        <div class="flex flex-wrap gap-2">
          <span
            v-for="f in filters"
            :key="f.flag"
            class="inline-flex items-center gap-1.5 text-xs px-2.5 py-1 rounded bg-white/[0.03] border border-white/[0.08]"
          >
            <span class="text-white/50">{{ f.name }}</span>
            <code class="text-[10px] font-mono text-white/25">{{ f.flag }}</code>
          </span>
        </div>
      </div>

      <!-- Engine extras -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Engine
        </p>
        <div class="grid grid-cols-2 gap-3">
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              io_uring + Keep-Alive
            </p>
            <p class="text-xs text-white/30">
              Ring de 8192 SQEs, pool de 256 conexões persistentes, reuso de sockets TLS/TCP. Fallback para poll()/kqueue.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              Template patching
            </p>
            <p class="text-xs text-white/30">
              Buffers HTTP/DNS pré-compilados, patch sub-microssegundo só do slice FUZZ e do Content-Length.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              Resume
            </p>
            <p class="text-xs text-white/30">
              Pause com Ctrl+C, resume do offset exato de byte no mmap.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              Sharding
            </p>
            <p class="text-xs text-white/30">
              --shard N/M para fuzzing distribuído com permutação BlackRock, zero overlap.
            </p>
          </div>
        </div>
      </div>

      <!-- Example -->
      <div class="p-6 ef-card ef-card-line">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Exemplo
        </p>
        <div class="p-4 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs leading-relaxed overflow-x-auto">
          <pre class="text-white/40"><span class="text-white/25">$</span> <span class="text-white/60">zb dir -u http://target.local -w common.txt -x php,bak -t 10</span>

STATUS  SIZE    WORDS   LINES   URL
200     1166    36      13      http://target.local/favicon.ico
301     178     7       8       http://target.local/admin
200     4821    210     92      http://target.local/login.php
403     153     6       8       http://target.local/.git/config
200     980     24      11      http://target.local/backup.bak</pre>
        </div>
      </div>
    </div>
  </div>
</template>
