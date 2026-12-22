<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'plan-max'] })

const modules = [
  'SQLi', 'XSS', 'SSRF', 'XXE', 'SSTI', 'LFI', 'CmdInject', 'IDOR',
  'JWT', 'OAuth', 'CORS', 'GraphQL', 'ReqSmuggling', 'Deserialization',
  'NoSQLi', 'ProtoPollution', 'CloudMisconfig', 'CachePoisoning', 'CRLF',
  'OpenRedirect', 'HostHeader', 'Actuator', 'MassAssign', 'SubTakeover',
  'WebSocket', 'RaceCondition', 'FileUpload', 'Secrets', 'Clickjacking'
]

const apiClient = [
  'Collections', 'Environments', 'Auth injectors',
  'Variable interpolation', 'Scripting', 'Runner + assertions'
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

const { data: release } = useAsyncData('anarcry-release', () =>
  $api<GhRelease>('/v1/tools/anarcry/release'),
{ default: () => null }
)

const version = computed(() => release.value?.tag_name ?? '')

function findAsset(suffix: string): string {
  const asset = release.value?.assets.find(a => a.name.endsWith(suffix))
  return asset?.browser_download_url ?? ''
}

const downloads = computed(() => [
  { os: 'macOS', icon: 'i-lucide-laptop', files: [{ label: '.dmg', url: findAsset('.dmg') }].filter(f => f.url) },
  { os: 'Windows', icon: 'i-lucide-app-window', files: [{ label: '.msi', url: findAsset('.msi') }].filter(f => f.url) },
  { os: 'Linux', icon: 'i-lucide-terminal', files: [{ label: '.deb (amd64)', url: findAsset('_amd64.deb') }].filter(f => f.url) },
  { os: 'Universal', icon: 'i-lucide-coffee', files: [{ label: '.jar', url: findAsset('.jar') }].filter(f => f.url) }
].filter(d => d.files.length))
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-3xl mx-auto">
      <div class="flex items-center gap-4 mb-2">
        <img
          src="/logos/anarcry.webp"
          alt="AnarCry"
          class="w-28 h-28 object-contain shrink-0"
        >
        <div>
          <h1 class="text-2xl font-bold tracking-tight text-white">
            AnarCry
          </h1>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded bg-emerald-500/10 text-emerald-400 border border-emerald-500/20">
            Plano máximo
          </span>
        </div>
      </div>
      <p class="text-sm text-white/30 mb-6">
        Scanner de segurança para bug bounty, escrito em Java.
      </p>

      <div class="flex items-center gap-3 mb-10">
        <a
          href="https://github.com/effront/anarcry"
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
          href="https://github.com/effront/anarcry/releases"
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
              Módulos
            </p>
            <p class="text-sm text-white/60">
              44 módulos de ataque, execução paralela
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Scoring
            </p>
            <p class="text-sm text-white/60">
              CVSS v3.1 automático por achado
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Base de conhecimento
            </p>
            <p class="text-sm text-white/60">
              47 entradas, 2329 payloads, 282 CVEs
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              WAF
            </p>
            <p class="text-sm text-white/60">
              Detecção de 15 providers + circuit breaker
            </p>
          </div>
        </div>
        <div class="flex items-center gap-2 flex-wrap mt-4">
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Java 27</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Linux / Windows / macOS</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">AGPL-3.0</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">CVSS v3.1</span>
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
        <div class="grid sm:grid-cols-2 gap-4">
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

      <!-- Execução -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Execução
        </p>
        <div class="flex flex-col gap-3">
          <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
            <span class="text-white/25">$</span> java -jar anarcry-2.6.0.jar
          </div>
          <p class="text-xs text-white/30">
            Requer JRE 27+. Pacotes nativos (.dmg, .msi, .deb) já trazem o runtime embutido.
          </p>
        </div>
      </div>

      <!-- Interfaces -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Interfaces
        </p>
        <div class="grid grid-cols-3 gap-3">
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              GUI Swing
            </p>
            <p class="text-xs text-white/30">
              Dashboard visual com achados, severidade e detalhes.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              TUI
            </p>
            <p class="text-xs text-white/30">
              Interface de terminal para pipelines e headless.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              AI Assistant
            </p>
            <p class="text-xs text-white/30">
              Triagem e explicação de achados assistida.
            </p>
          </div>
        </div>
      </div>

      <!-- Módulos -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <div class="flex items-center justify-between mb-4">
          <p class="text-xs font-bold tracking-widest uppercase text-white/30">
            Módulos de ataque
          </p>
          <span class="text-[10px] font-mono text-white/20">44 no total</span>
        </div>
        <p class="text-sm text-white/40 mb-3">
          Cobertura OWASP Top 10, recon, cripto/infra e OAST para blind detection.
        </p>
        <div class="flex flex-wrap gap-2">
          <code
            v-for="m in modules"
            :key="m"
            class="text-[10px] font-mono px-2 py-1 rounded bg-white/[0.03] text-white/40 border border-white/[0.08]"
          >
            {{ m }}
          </code>
        </div>
      </div>

      <!-- API Client -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          API Client embutido
        </p>
        <p class="text-sm text-white/40 mb-3">
          Cliente HTTP inspirado no Bruno, integrado ao scanner.
        </p>
        <div class="flex flex-wrap gap-2">
          <span
            v-for="feat in apiClient"
            :key="feat"
            class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/35 border border-white/[0.08]"
          >
            {{ feat }}
          </span>
        </div>
      </div>

      <!-- Export -->
      <div class="p-6 ef-card ef-card-line">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Export de relatórios
        </p>
        <p class="text-sm text-white/40 mb-3">
          Achados exportados prontos para submissão em plataformas de bug bounty, com score CVSS v3.1 e evidências.
        </p>
        <div class="flex flex-wrap gap-2">
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/35 border border-white/[0.08]">HackerOne</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/35 border border-white/[0.08]">Bugcrowd</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/35 border border-white/[0.08]">OAST blind detection</span>
        </div>
      </div>
    </div>
  </div>
</template>
