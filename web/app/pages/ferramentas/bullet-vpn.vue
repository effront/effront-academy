<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const coreFeatures = [
  'Perfis múltiplos com switch em um clique',
  'WireGuard (wg-quick) + OpenVPN (daemon)',
  'Status real-time RX/TX de /proc/net/dev',
  'Config store: SQLite + AES-256-GCM',
  'Import .conf (WG) ou .ovpn (OpenVPN)',
  'Auto-connect no startup com perfil padrão',
  'Custom MTU e DNS por perfil',
  'Server health com ping a cada 30s'
]

const securityFeatures = [
  { name: 'Kill Switch', desc: 'iptables OUTPUT chain bloqueando tráfego fora do tunnel' },
  { name: 'Lockdown Mode', desc: 'Firewall persistente bloqueando TODO tráfego non-VPN' },
  { name: 'DNS Protection', desc: 'iptables DNAT forçando DNS pelo tunnel' },
  { name: 'Content Blockers', desc: 'Ads, trackers, malware via AdGuard DNS' },
  { name: 'PresharedKey', desc: 'PSK quantum-resistant por perfil (WireGuard)' },
  { name: 'DAITA', desc: 'Traffic padding contra análise de padrão' },
  { name: 'Split Tunneling', desc: 'Routing per-app via cgroup (Linux)' }
]

const obfuscation = [
  { name: 'UDP2TCP', desc: 'WireGuard UDP encapsulado em TCP fake (udp2raw)' },
  { name: 'Shadowsocks', desc: 'Tunnel AES-256-GCM via ss-local' },
  { name: 'obfs4', desc: 'Pluggable transport bridge (obfs4proxy)' },
  { name: 'Multi-hop', desc: 'Chain de dois perfis VPN para double encryption' }
]

const sshFeatures = [
  'Local, remote e dynamic (SOCKS) port forwarding',
  'Tunnel profiles salvos (ex: "DBeaver:15432")',
  'Auto-start vinculado a perfis VPN',
  'Auto-reconnect que sobrevive mudança de rede'
]

interface GhAsset {
  name: string
  browser_download_url: string
}

interface GhRelease {
  tag_name: string
  assets: GhAsset[]
}

const { data: release } = await useAsyncData('bullet-vpn-release', () =>
  $fetch<GhRelease>('https://api.github.com/repos/bulletdev/bullet-vpn/releases/latest'),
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
      { label: '.deb (amd64)', url: findAsset('_amd64.deb') },
      { label: '.AppImage (amd64)', url: findAsset('_amd64.AppImage') }
    ].filter(f => f.url)
  },
  {
    os: 'Windows',
    icon: 'i-lucide-monitor',
    files: [
      { label: '.exe Installer (x64)', url: findAsset('_x64-setup.exe') },
      { label: '.msi (x64)', url: findAsset('_x64_en-US.msi') }
    ].filter(f => f.url)
  },
  {
    os: 'macOS',
    icon: 'i-lucide-laptop',
    files: [
      { label: '.dmg (Apple Silicon)', url: findAsset('_aarch64.dmg') }
    ].filter(f => f.url)
  }
])
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-3xl mx-auto">
      <div class="flex items-center gap-4 mb-2">
        <img
          src="/logos/bullet-vpn.webp"
          alt="Bullet VPN"
          class="w-16 h-16 object-contain"
        >
        <h1 class="text-2xl font-bold tracking-tight text-white">
          Bullet VPN
        </h1>
      </div>
      <p class="text-sm text-white/30 mb-6">
        Client VPN self-hosted com WireGuard e OpenVPN.
      </p>

      <div class="flex items-center gap-3 mb-10">
        <a
          href="https://github.com/bulletdev/bullet-vpn"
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
          href="https://github.com/bulletdev/bullet-vpn/releases"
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
        <div class="grid grid-cols-2 gap-3 mb-4">
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Binary
            </p>
            <p class="text-sm text-white/60">
              ~5 MB (vs ~150 MB Electron)
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Memory
            </p>
            <p class="text-sm text-white/60">
              ~30 MB (vs ~150 MB+ Electron)
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Startup
            </p>
            <p class="text-sm text-white/60">
              &lt; 1s
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Encryption
            </p>
            <p class="text-sm text-white/60">
              Curve25519 + PresharedKey
            </p>
          </div>
        </div>
        <div class="flex items-center gap-2 flex-wrap">
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Rust + Tauri 2</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">React 19</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Linux / Windows / macOS</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">AGPL-3.0</span>
          <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/30 border border-white/[0.08]">Zero logs</span>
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
          Build from source
        </p>
        <div class="flex flex-col gap-3">
          <div>
            <p class="text-xs text-white/25 mb-1.5">
              Pre-requisitos (Linux)
            </p>
            <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
              <span class="text-white/25">$</span> sudo apt install wireguard openvpn libwebkit2gtk-4.1-dev
            </div>
          </div>
          <div>
            <p class="text-xs text-white/25 mb-1.5">
              Build from source
            </p>
            <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50 leading-relaxed">
              <span class="text-white/25">$</span> git clone https://github.com/bulletdev/bullet-vpn.git<br>
              <span class="text-white/25">$</span> cd bullet-vpn && npm install<br>
              <span class="text-white/25">$</span> npx tauri dev
            </div>
          </div>
          <div>
            <p class="text-xs text-white/25 mb-1.5">
              Build release
            </p>
            <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50 leading-relaxed">
              <span class="text-white/25">$</span> npx tauri build<br>
              <span class="text-white/20"># Linux: .deb, .AppImage | Windows: .exe, .msi | macOS: .dmg, .app</span>
            </div>
          </div>
        </div>
      </div>

      <!-- Core -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Core
        </p>
        <div class="flex flex-col gap-1.5">
          <div
            v-for="f in coreFeatures"
            :key="f"
            class="flex items-start gap-2 text-sm text-white/45"
          >
            <span class="text-white/15 mt-0.5">-</span>
            <span>{{ f }}</span>
          </div>
        </div>
      </div>

      <!-- Security -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Segurança
        </p>
        <div class="flex flex-col gap-2">
          <div
            v-for="s in securityFeatures"
            :key="s.name"
            class="flex items-start gap-3 p-2 rounded-lg"
          >
            <span class="text-sm font-bold text-white/60 w-36 shrink-0">{{ s.name }}</span>
            <span class="text-xs text-white/35">{{ s.desc }}</span>
          </div>
        </div>
      </div>

      <!-- Obfuscation -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Obfuscation
        </p>
        <div class="grid sm:grid-cols-2 gap-3">
          <div
            v-for="o in obfuscation"
            :key="o.name"
            class="p-3 border border-white/[0.08] rounded-lg"
          >
            <p class="text-sm font-bold text-white/60 mb-1">
              {{ o.name }}
            </p>
            <p class="text-xs text-white/30">
              {{ o.desc }}
            </p>
          </div>
        </div>
      </div>

      <!-- SSH Tunnels -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          SSH Tunnels
        </p>
        <div class="flex flex-col gap-1.5">
          <div
            v-for="f in sshFeatures"
            :key="f"
            class="flex items-start gap-2 text-sm text-white/45"
          >
            <span class="text-white/15 mt-0.5">-</span>
            <span>{{ f }}</span>
          </div>
        </div>
      </div>

      <!-- Architecture -->
      <div class="p-6 ef-card ef-card-line">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Stack
        </p>
        <div class="flex flex-col gap-1">
          <div class="flex items-center justify-between p-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <span class="text-sm text-white/50">Desktop</span>
            <span class="text-xs text-white/30">Tauri 2 (Rust + system WebView)</span>
          </div>
          <div class="flex items-center justify-between p-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <span class="text-sm text-white/50">Frontend</span>
            <span class="text-xs text-white/30">React 19 + TypeScript + Tailwind</span>
          </div>
          <div class="flex items-center justify-between p-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <span class="text-sm text-white/50">VPN Tunnel</span>
            <span class="text-xs text-white/30">WireGuard (wg-quick) + OpenVPN (daemon)</span>
          </div>
          <div class="flex items-center justify-between p-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <span class="text-sm text-white/50">Firewall</span>
            <span class="text-xs text-white/30">iptables (kill switch + DNS DNAT)</span>
          </div>
          <div class="flex items-center justify-between p-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <span class="text-sm text-white/50">Persistence</span>
            <span class="text-xs text-white/30">SQLite + AES-256-GCM</span>
          </div>
          <div class="flex items-center justify-between p-2 rounded-lg hover:bg-white/[0.02] transition-colors">
            <span class="text-sm text-white/50">Build</span>
            <span class="text-xs text-white/30">Vite 6 + Tauri bundler</span>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
