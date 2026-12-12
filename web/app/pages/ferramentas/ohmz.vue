<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const scanTypes = [
  { flag: '-sS', name: 'SYN', desc: 'Half-open scan, rápido e stealth (padrão)' },
  { flag: '-sT', name: 'Connect', desc: 'Handshake completo, sem root' },
  { flag: '-sF', name: 'FIN', desc: 'Evita firewalls stateless' },
  { flag: '-sX', name: 'XMAS', desc: 'FIN+PSH+URG, evita firewalls stateless' },
  { flag: '-sN', name: 'NULL', desc: 'Sem flags, evita firewalls stateless' },
  { flag: '-sA', name: 'ACK', desc: 'Mapeia regras de firewall' },
  { flag: '-sW', name: 'Window', desc: 'Detecta open via window size' },
  { flag: '-sU', name: 'UDP', desc: 'Payloads por protocolo (DNS, SNMP, NTP)' },
  { flag: '-sY', name: 'SCTP INIT', desc: 'Equivalente ao SYN scan para SCTP' },
  { flag: '-sZ', name: 'SCTP COOKIE-ECHO', desc: 'Evita firewalls INIT-only' },
  { flag: '-sO', name: 'IP Protocol', desc: 'Enumera protocolos IP suportados' }
]

const services = [
  'HTTP', 'SSH', 'TLS/SSL', 'FTP', 'SMTP', 'MySQL', 'PostgreSQL',
  'Redis', 'Memcached', 'MongoDB', 'MQTT', 'AMQP', 'RDP', 'SMB', 'FastAPI'
]

const scripts = [
  'http-title', 'http-robots', 'http-openapi', 'http-docs', 'http-404',
  'http-proxy', 'ssh-hostkey', 'smtp-commands', 'mysql-info', 'ssl-cert',
  'smb2-security', 'ldap-rootdse', 'xmpp-info', 'socks-auth', 'rdp-ntlm'
]

interface GhAsset {
  name: string
  browser_download_url: string
}

interface GhRelease {
  tag_name: string
  assets: GhAsset[]
}

const { data: release } = await useAsyncData('ohmz-release', () =>
  $fetch<GhRelease>('https://api.github.com/repos/effront/OhmZ/releases/latest'),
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

const evasion = [
  { name: 'Decoy IPs', flag: '-D' },
  { name: 'Fragmentation', flag: '-f' },
  { name: 'Source Port', flag: '-g' },
  { name: 'TTL Control', flag: '--ttl' },
  { name: 'Scan Delay', flag: '--scan-delay' },
  { name: 'Bad Checksum', flag: '--badsum' },
  { name: 'Data Length', flag: '--data-length' }
]
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-3xl mx-auto">
      <div class="flex items-center gap-4 mb-2">
        <img
          src="/logos/ohmz.png"
          alt="OhmZ"
          class="w-20 h-20 object-contain"
        >
        <h1 class="text-2xl font-bold tracking-tight text-white">
          OhmZ
        </h1>
      </div>
      <p class="text-sm text-white/30 mb-6">
        Network scanner de alta performance, escrito em Zig.
      </p>

      <div class="flex items-center gap-3 mb-10">
        <a
          href="https://github.com/effront/OhmZ"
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
          href="https://github.com/effront/OhmZ/releases"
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
              100K+ pps (AF_PACKET), 500K+ pps (io_uring)
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Memory
            </p>
            <p class="text-sm text-white/60">
              &lt; 50MB RSS para /16 full-port scan
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Binary
            </p>
            <p class="text-sm text-white/60">
              &lt; 5MB estático, sem libc, sem libpcap
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-[10px] font-bold tracking-wider uppercase text-white/25 mb-1">
              Stateless
            </p>
            <p class="text-sm text-white/60">
              SYN cookies via SipHash-2-4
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
            <span class="text-white/25">$</span> curl -sSL https://raw.githubusercontent.com/effront/OhmZ/main/install.sh | sh
          </div>
          <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
            <span class="text-white/25">$</span> brew tap effront/tap && brew install ohmz
          </div>
          <div class="p-3 bg-[#111111] border border-white/[0.08] rounded-lg font-mono text-xs text-white/50">
            <span class="text-white/25">$</span> docker run --cap-add=NET_RAW ghcr.io/effront/ohmz -sS 192.168.1.0/24
          </div>
        </div>
      </div>

      <!-- Scan Types -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Tipos de scan
        </p>
        <div class="flex flex-col gap-1">
          <div
            v-for="s in scanTypes"
            :key="s.flag"
            class="flex items-center gap-3 p-2 rounded-lg hover:bg-white/[0.02] transition-colors"
          >
            <code class="text-xs font-mono text-white/50 w-10 shrink-0">{{ s.flag }}</code>
            <span class="text-sm font-bold text-white/70 w-32 shrink-0">{{ s.name }}</span>
            <span class="text-xs text-white/35">{{ s.desc }}</span>
          </div>
        </div>
      </div>

      <!-- Service Detection -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Service Detection (-sV)
        </p>
        <p class="text-sm text-white/40 mb-3">
          Banner grabbing e fingerprinting para 15+ protocolos.
        </p>
        <div class="flex flex-wrap gap-2">
          <span
            v-for="svc in services"
            :key="svc"
            class="text-[10px] font-bold tracking-wider uppercase px-2 py-1 rounded bg-white/[0.03] text-white/35 border border-white/[0.08]"
          >
            {{ svc }}
          </span>
        </div>
      </div>

      <!-- Scripts -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Script Scanning (-sC)
        </p>
        <p class="text-sm text-white/40 mb-3">
          15 plugins comptime, zero-cost dispatch.
        </p>
        <div class="flex flex-wrap gap-2">
          <code
            v-for="scr in scripts"
            :key="scr"
            class="text-[10px] font-mono px-2 py-1 rounded bg-white/[0.03] text-white/40 border border-white/[0.08]"
          >
            {{ scr }}
          </code>
        </div>
      </div>

      <!-- Evasion -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Firewall / IDS Evasion
        </p>
        <div class="flex flex-wrap gap-2">
          <span
            v-for="e in evasion"
            :key="e.flag"
            class="inline-flex items-center gap-1.5 text-xs px-2.5 py-1 rounded bg-white/[0.03] border border-white/[0.08]"
          >
            <span class="text-white/50">{{ e.name }}</span>
            <code class="text-[10px] font-mono text-white/25">{{ e.flag }}</code>
          </span>
        </div>
      </div>

      <!-- Extra features -->
      <div class="p-6 ef-card ef-card-line mb-6">
        <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-4">
          Extras
        </p>
        <div class="grid grid-cols-2 gap-3">
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              OS Fingerprinting
            </p>
            <p class="text-xs text-white/30">
              TTL, Window size, TCP options. Linux, Windows, macOS, FreeBSD, Cisco IOS.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              Traceroute
            </p>
            <p class="text-xs text-white/30">
              UDP probes com TTL incremental, auto-stop, multi-threaded.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              Resume
            </p>
            <p class="text-xs text-white/30">
              Pause com Ctrl+C, resume do índice exato.
            </p>
          </div>
          <div class="p-3 border border-white/[0.08] rounded-lg">
            <p class="text-sm font-bold text-white/60 mb-1">
              Sharding
            </p>
            <p class="text-xs text-white/30">
              --shard N/M para scan distribuído, zero overlap.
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
          <pre class="text-white/40"><span class="text-white/25">$</span> <span class="text-white/60">sudo ohmz -sS -sV -sC 192.168.1.100</span>

PORT      STATE   SERVICE        VERSION
22/tcp    open    ssh            OpenSSH 8.9p1 Ubuntu
80/tcp    open    nginx          nginx/1.24.0
443/tcp   open    ssl/nginx      nginx/1.24.0
3306/tcp  open    mysql          MySQL 8.0.36
8443/tcp  open    ssl/CloudPanel nginx/1.24.0

| http-title (80): CloudPanel - Login
| ssl-cert (443): CN=server.example.com
| mysql-info (3306): MySQL 8.0.36, auth=caching_sha2_password
| ssh-hostkey (22): OpenSSH 8.9p1 Ubuntu</pre>
        </div>
      </div>
    </div>
  </div>
</template>
