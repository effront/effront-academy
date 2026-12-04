<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { $api } = useApi()
const toast = useToast()

interface VpnData {
  assigned_ip: string
  config_data: string
  created_at: string
}

const vpnConfig = ref<VpnData | null>(null)
const loading = ref(false)
const setupLoading = ref(false)
const activeTab = ref<'windows' | 'macos' | 'linux'>('linux')
const downloadReady = ref(false)

async function loadVpnStatus() {
  loading.value = true
  try {
    const status = await $api<{ configured: boolean, assigned_ip: string | null }>('/v1/labs/vpn/status')
    if (status.configured && status.assigned_ip) {
      const configRes = await $api<{ config: string }>('/v1/labs/vpn/config')
      vpnConfig.value = {
        assigned_ip: status.assigned_ip,
        config_data: configRes.config,
        created_at: ''
      }
    }
  } catch {
    vpnConfig.value = null
  } finally {
    loading.value = false
  }
}

async function setupVpn() {
  setupLoading.value = true
  try {
    const data = await $api<{ vpn: { assigned_ip: string, created_at: string }, config: string }>('/v1/labs/vpn/setup', { method: 'POST' })
    vpnConfig.value = {
      assigned_ip: data.vpn.assigned_ip,
      config_data: data.config,
      created_at: data.vpn.created_at
    }
    toast.add({ title: 'VPN configurada com sucesso', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    const msg = err?.data?.error?.message || 'Erro ao configurar VPN'
    toast.add({ title: msg, color: 'error' })
  } finally {
    setupLoading.value = false
  }
}

function downloadConfig() {
  if (!vpnConfig.value?.config_data) return
  const blob = new Blob([vpnConfig.value.config_data], { type: 'text/plain' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = 'effront-labs.conf'
  a.click()
  URL.revokeObjectURL(url)
  downloadReady.value = true
}

onMounted(() => {
  loadVpnStatus()
})

const osTabs = [
  { key: 'windows' as const, label: 'Windows', icon: 'i-lucide-monitor' },
  { key: 'macos' as const, label: 'macOS', icon: 'i-lucide-laptop' },
  { key: 'linux' as const, label: 'Linux', icon: 'i-lucide-terminal' }
]
</script>

<template>
  <div class="py-16 px-6 ef-page-glow">
    <div class="max-w-3xl mx-auto">
      <!-- Header -->
      <div class="flex items-center gap-3 mb-2">
        <UIcon
          name="i-lucide-server"
          class="w-6 h-6 text-white/50"
        />
        <h1 class="text-2xl font-bold tracking-tight text-white">
          Labs & Conectividade
        </h1>
      </div>
      <p class="text-sm text-white/30 mb-10">
        Configure sua VPN para acessar os laboratorios da plataforma.
      </p>

      <!-- Loading -->
      <div
        v-if="loading"
        class="flex items-center justify-center py-20"
      >
        <UIcon
          name="i-lucide-loader-2"
          class="w-6 h-6 animate-spin text-white/20"
        />
      </div>

      <template v-else>
        <!-- No VPN configured yet -->
        <div
          v-if="!vpnConfig"
          class="space-y-8"
        >
          <!-- Setup card -->
          <div
            class="relative overflow-hidden rounded-xl p-8 text-center"
            style="background: linear-gradient(135deg, rgba(16,185,129,0.06) 0%, rgba(0,0,0,0) 60%); border: 1px solid rgba(16,185,129,0.12);"
          >
            <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-emerald-500/40 via-emerald-500/10 to-transparent" />
            <div class="w-14 h-14 rounded-2xl bg-emerald-500/10 flex items-center justify-center mx-auto mb-5">
              <UIcon
                name="i-lucide-shield"
                class="w-7 h-7 text-emerald-400"
              />
            </div>
            <h2 class="text-lg font-bold text-white mb-2">
              Configure sua VPN
            </h2>
            <p class="text-sm text-white/40 mb-6 max-w-md mx-auto">
              A VPN conecta sua maquina a rede de laboratorios. Voce recebe um IP privado e acesso
              direto aos targets isolados, tudo criptografado via WireGuard.
            </p>
            <button
              :disabled="setupLoading"
              class="inline-flex items-center gap-2 px-6 py-3 rounded-lg bg-emerald-500 text-black font-bold text-sm transition-all duration-300 hover:bg-emerald-400 hover:shadow-[0_0_20px_rgba(16,185,129,0.2)] hover:-translate-y-0.5 disabled:opacity-50"
              @click="setupVpn"
            >
              <UIcon
                v-if="setupLoading"
                name="i-lucide-loader-2"
                class="w-4 h-4 animate-spin"
              />
              <UIcon
                v-else
                name="i-lucide-key-round"
                class="w-4 h-4"
              />
              {{ setupLoading ? 'Gerando chaves...' : 'Gerar configuracao VPN' }}
            </button>
          </div>

          <!-- How it works -->
          <div class="space-y-4">
            <h3 class="text-sm font-bold text-white/50">
              Como funciona
            </h3>
            <div class="grid gap-3">
              <div
                v-for="(step, i) in [
                  { icon: 'i-lucide-key-round', title: 'Gere suas chaves', desc: 'Clique no botao acima. O servidor cria um par de chaves WireGuard unico pra voce.' },
                  { icon: 'i-lucide-download', title: 'Baixe a config', desc: 'Faca download do arquivo .conf e importe no WireGuard do seu sistema.' },
                  { icon: 'i-lucide-wifi', title: 'Conecte', desc: 'Ative a conexao VPN. Voce recebe um IP na rede 10.13.x.x.' },
                  { icon: 'i-lucide-target', title: 'Ataque', desc: 'Inicie um lab em qualquer aula. O target fica acessivel na sua rede VPN.' }
                ]"
                :key="i"
                class="flex items-start gap-4 p-4 ef-card"
              >
                <div class="w-8 h-8 rounded-lg bg-white/[0.04] border border-white/[0.06] flex items-center justify-center shrink-0">
                  <UIcon
                    :name="step.icon"
                    class="w-4 h-4 text-white/30"
                  />
                </div>
                <div>
                  <p class="text-sm font-bold text-white mb-0.5">
                    {{ step.title }}
                  </p>
                  <p class="text-xs text-white/35 leading-relaxed">
                    {{ step.desc }}
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- VPN configured -->
        <div
          v-else
          class="space-y-8"
        >
          <!-- Status card -->
          <div
            class="relative overflow-hidden rounded-xl"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.045), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-emerald-500/40 via-emerald-500/10 to-transparent" />
            <div class="p-6">
              <div class="flex items-center justify-between mb-5">
                <div class="flex items-center gap-3">
                  <div class="w-2.5 h-2.5 rounded-full bg-emerald-400 animate-pulse" />
                  <p class="text-sm font-bold text-white">
                    VPN configurada
                  </p>
                </div>
                <span class="text-[10px] font-bold tracking-widest uppercase text-white/20">WireGuard</span>
              </div>

              <div class="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-5">
                <div class="p-3 rounded-lg bg-white/[0.03] border border-white/[0.06]">
                  <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                    Seu IP na rede
                  </p>
                  <p class="text-base font-mono font-bold text-white">
                    {{ vpnConfig.assigned_ip }}
                  </p>
                </div>
                <div class="p-3 rounded-lg bg-white/[0.03] border border-white/[0.06]">
                  <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                    Servidor
                  </p>
                  <p class="text-base font-mono font-bold text-white">
                    labs.effront.gg
                  </p>
                </div>
              </div>

              <button
                class="flex items-center justify-center gap-2 w-full px-4 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.1)] hover:-translate-y-0.5"
                @click="downloadConfig"
              >
                <UIcon
                  name="i-lucide-download"
                  class="w-4 h-4"
                />
                Baixar effront-labs.conf
              </button>
            </div>
          </div>

          <!-- OS Instructions -->
          <div>
            <h3 class="text-sm font-bold text-white/50 mb-4">
              Instrucoes de instalacao
            </h3>

            <!-- OS tabs -->
            <div class="flex items-center gap-1 p-1 rounded-lg bg-white/[0.03] border border-white/[0.06] mb-5 w-fit">
              <button
                v-for="tab in osTabs"
                :key="tab.key"
                class="flex items-center gap-2 px-4 py-2 rounded-md text-xs font-bold transition-all"
                :class="activeTab === tab.key
                  ? 'bg-white/[0.08] text-white'
                  : 'text-white/35 hover:text-white/60'"
                @click="activeTab = tab.key"
              >
                <UIcon
                  :name="tab.icon"
                  class="w-3.5 h-3.5"
                />
                {{ tab.label }}
              </button>
            </div>

            <!-- Windows -->
            <div
              v-if="activeTab === 'windows'"
              class="space-y-3"
            >
              <div
                v-for="(step, i) in [
                  { title: 'Instale o WireGuard', desc: 'Baixe e instale em wireguard.com/install. Execute o instalador .msi.' },
                  { title: 'Importe a configuracao', desc: 'Abra o WireGuard, clique em Import tunnel(s) from file e selecione o arquivo effront-labs.conf que voce baixou.' },
                  { title: 'Ative a conexao', desc: 'Clique em Activate no tunnel importado. O status deve mudar para Active.' },
                  { title: 'Teste a conexao', desc: 'Abra o PowerShell e rode: ping 10.13.0.1. Se responder, esta conectado.' }
                ]"
                :key="i"
                class="flex items-start gap-3 p-4 ef-card"
              >
                <span class="w-6 h-6 rounded-full bg-white/[0.06] border border-white/[0.08] flex items-center justify-center text-xs font-bold text-white/40 shrink-0">{{ i + 1 }}</span>
                <div>
                  <p class="text-sm font-bold text-white mb-0.5">
                    {{ step.title }}
                  </p>
                  <p class="text-xs text-white/35 leading-relaxed">
                    {{ step.desc }}
                  </p>
                </div>
              </div>
            </div>

            <!-- macOS -->
            <div
              v-if="activeTab === 'macos'"
              class="space-y-3"
            >
              <div
                v-for="(step, i) in [
                  { title: 'Instale o WireGuard', desc: 'Via Homebrew: brew install wireguard-tools. Ou baixe o app na App Store buscando WireGuard.' },
                  { title: 'Importe a configuracao', desc: 'App Store: abra o app, clique em + > Import tunnel(s) from file. CLI: copie effront-labs.conf para /etc/wireguard/.' },
                  { title: 'Ative a conexao', desc: 'App: clique Activate. CLI: sudo wg-quick up effront-labs' },
                  { title: 'Teste a conexao', desc: 'No Terminal: ping 10.13.0.1' }
                ]"
                :key="i"
                class="flex items-start gap-3 p-4 ef-card"
              >
                <span class="w-6 h-6 rounded-full bg-white/[0.06] border border-white/[0.08] flex items-center justify-center text-xs font-bold text-white/40 shrink-0">{{ i + 1 }}</span>
                <div>
                  <p class="text-sm font-bold text-white mb-0.5">
                    {{ step.title }}
                  </p>
                  <p class="text-xs text-white/35 leading-relaxed">
                    {{ step.desc }}
                  </p>
                </div>
              </div>
            </div>

            <!-- Linux -->
            <div
              v-if="activeTab === 'linux'"
              class="space-y-3"
            >
              <div
                v-for="(step, i) in [
                  { title: 'Instale o WireGuard', desc: 'sudo apt install wireguard (Debian/Ubuntu) ou sudo pacman -S wireguard-tools (Arch)' },
                  { title: 'Copie a configuracao', desc: 'sudo cp effront-labs.conf /etc/wireguard/effront-labs.conf' },
                  { title: 'Ative a conexao', desc: 'sudo wg-quick up effront-labs' },
                  { title: 'Teste a conexao', desc: 'ping 10.13.0.1. Para desconectar: sudo wg-quick down effront-labs' }
                ]"
                :key="i"
                class="flex items-start gap-3 p-4 ef-card"
              >
                <span class="w-6 h-6 rounded-full bg-white/[0.06] border border-white/[0.08] flex items-center justify-center text-xs font-bold text-white/40 shrink-0">{{ i + 1 }}</span>
                <div>
                  <p class="text-sm font-bold text-white mb-0.5">
                    {{ step.title }}
                  </p>
                  <p class="text-xs text-white/35 leading-relaxed">
                    {{ step.desc }}
                  </p>
                </div>
              </div>
            </div>
          </div>

          <!-- Link to labs -->
          <div class="p-5 ef-card ef-card-line">
            <div class="flex items-center justify-between">
              <div>
                <p class="text-sm font-bold text-white mb-0.5">
                  Pronto pra praticar?
                </p>
                <p class="text-xs text-white/35">
                  Explore os laboratorios disponiveis
                </p>
              </div>
              <NuxtLink
                to="/labs"
                class="flex items-center gap-2 px-4 py-2 rounded-lg bg-white/[0.06] border border-white/[0.08] text-xs font-bold text-white/60 hover:text-white hover:border-white/[0.14] transition-all"
              >
                <UIcon
                  name="i-lucide-flask-conical"
                  class="w-3.5 h-3.5"
                />
                Ver Labs
              </NuxtLink>
            </div>
          </div>
        </div>
      </template>
    </div>
  </div>
</template>
