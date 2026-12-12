<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { user, logout, updateMe, sendPasswordReset, updateEmail, uploadAvatar, removeAvatar } = useAuth()

const avatarLoading = ref(false)
const avatarError = ref('')
const avatarInput = ref<HTMLInputElement | null>(null)

function triggerAvatarUpload() {
  avatarInput.value?.click()
}

async function onAvatarChange(e: Event) {
  const file = (e.target as HTMLInputElement).files?.[0]
  if (!file) return
  avatarError.value = ''
  avatarLoading.value = true
  try {
    await uploadAvatar(file)
  } catch (err: unknown) {
    const e = err as Record<string, Record<string, Record<string, string>>>
    avatarError.value = e?.data?.error?.message || 'Erro ao enviar avatar.'
  } finally {
    avatarLoading.value = false
    if (avatarInput.value) avatarInput.value.value = ''
  }
}

async function onRemoveAvatar() {
  avatarLoading.value = true
  try {
    await removeAvatar()
  } finally {
    avatarLoading.value = false
  }
}
const { $api } = useApi()
const toast = useToast()

const { data: certificates } = await useAsyncData('profile-certs', () =>
  $api<Array<{ code: string, issued_at: string, learning_path?: { title: string } }>>('/v1/certificates'),
{ default: () => [] })

// VPN state
interface VpnData {
  assigned_ip: string
  config_data: string
}

const vpnConfig = ref<VpnData | null>(null)
const vpnLoading = ref(false)
const vpnSetupLoading = ref(false)
const vpnTab = ref<'windows' | 'macos' | 'linux'>('linux')

async function loadVpnStatus() {
  vpnLoading.value = true
  try {
    const status = await $api<{ configured: boolean, assigned_ip: string | null }>('/v1/labs/vpn/status')
    if (status.configured && status.assigned_ip) {
      const configRes = await $api<{ config: string }>('/v1/labs/vpn/config')
      vpnConfig.value = {
        assigned_ip: status.assigned_ip,
        config_data: configRes.config
      }
    }
  } catch {
    vpnConfig.value = null
  } finally {
    vpnLoading.value = false
  }
}

async function setupVpn() {
  vpnSetupLoading.value = true
  try {
    const data = await $api<{ vpn: { assigned_ip: string }, config: string }>('/v1/labs/vpn/setup', { method: 'POST' })
    vpnConfig.value = {
      assigned_ip: data.vpn.assigned_ip,
      config_data: data.config
    }
    toast.add({ title: 'VPN configurada com sucesso', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    toast.add({ title: err?.data?.error?.message || 'Erro ao configurar VPN', color: 'error' })
  } finally {
    vpnSetupLoading.value = false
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
}

async function regenerateVpn() {
  vpnSetupLoading.value = true
  try {
    const data = await $api<{ vpn: { assigned_ip: string }, config: string }>('/v1/labs/vpn/setup', { method: 'POST' })
    vpnConfig.value = {
      assigned_ip: data.vpn.assigned_ip,
      config_data: data.config
    }
    toast.add({ title: 'Chaves regeneradas', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    toast.add({ title: err?.data?.error?.message || 'Erro ao regenerar', color: 'error' })
  } finally {
    vpnSetupLoading.value = false
  }
}

onMounted(() => {
  loadVpnStatus()
})

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR')
}

function memberSince() {
  if (!user.value?.created_at) return ''
  return new Date(user.value.created_at).toLocaleDateString('pt-BR', { month: 'long', year: 'numeric' })
}

const roleLabel: Record<string, string> = {
  student: 'Estudante',
  editor: 'Editor',
  admin: 'Administrador'
}

const sections = [
  { key: 'details', label: 'Detalhes da conta', icon: 'i-lucide-user' },
  { key: 'preferences', label: 'Preferências', icon: 'i-lucide-sliders-horizontal' },
  { key: 'subscription', label: 'Assinatura', icon: 'i-lucide-credit-card' },
  { key: 'ctf', label: 'Times CTF', icon: 'i-lucide-swords' },
  { key: 'rooms', label: 'Desenvolver rooms', icon: 'i-lucide-box' },
  { key: 'vm-vpn', label: 'VMs e VPN', icon: 'i-lucide-server' }
]

const route = useRoute()
const activeSection = ref((route.query.tab as string) || 'details')

watch(() => route.query.tab, (tab) => {
  if (tab && sections.some(s => s.key === tab)) {
    activeSection.value = tab as string
  }
})

// Email change
const emailForm = ref('')
const emailMsg = ref('')
const emailError = ref('')
const emailLoading = ref(false)
const editingEmail = ref(false)

function startEditEmail() {
  emailForm.value = user.value?.email || ''
  editingEmail.value = true
  emailMsg.value = ''
  emailError.value = ''
}

async function submitEmail() {
  emailMsg.value = ''
  emailError.value = ''
  if (!emailForm.value.trim()) {
    emailError.value = 'Email não pode ser vazio.'
    return
  }
  try {
    emailLoading.value = true
    const res = await updateEmail(emailForm.value.trim())
    emailMsg.value = res.message || 'Email alterado.'
    editingEmail.value = false
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    emailError.value = err?.data?.error?.message || 'Erro ao alterar email.'
  } finally {
    emailLoading.value = false
  }
}

// Password magic link
const passwordMsg = ref('')
const passwordError = ref('')
const passwordLoading = ref(false)

async function requestPasswordReset() {
  passwordMsg.value = ''
  passwordError.value = ''
  try {
    passwordLoading.value = true
    const res = await sendPasswordReset()
    passwordMsg.value = res.message || 'Link enviado para seu email.'
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    passwordError.value = err?.data?.error?.message || 'Erro ao enviar link.'
  } finally {
    passwordLoading.value = false
  }
}

// Preferences toggles
const saving = ref<string | null>(null)

async function togglePref(key: string, value: unknown) {
  saving.value = key
  try {
    await updateMe({ [key]: value })
  } catch { /* silently fail */ } finally {
    saving.value = null
  }
}

// VM Region
const vmRegions = [
  { value: 'sa-east-1', label: 'América do Sul (São Paulo)' },
  { value: 'us-east-1', label: 'América do Norte (Virginia)' },
  { value: 'eu-central-1', label: 'Europa (Frankfurt)' }
]

async function setVmRegion(region: string) {
  await togglePref('vm_region', region)
}

// Voucher
const voucherCode = ref('')
const voucherMsg = ref('')
const voucherError = ref('')

async function redeemVoucher() {
  voucherMsg.value = ''
  voucherError.value = ''
  if (!voucherCode.value.trim()) {
    voucherError.value = 'Insira um código.'
    return
  }
  // TODO: backend endpoint for vouchers
  voucherError.value = 'Sistema de vouchers em implementação.'
}

// Social links
const socialPrefixes: Record<string, string> = {
  github: 'https://github.com/',
  linkedin: 'https://linkedin.com/in/',
  twitter: 'https://x.com/'
}

function extractUsername(url: string | undefined | null, prefix: string): string {
  if (!url) return ''
  if (url.startsWith(prefix)) return url.slice(prefix.length).replace(/\/+$/, '')
  const match = url.match(/\/([^/]+)\/?$/)
  return match?.[1] || url
}

const socialForm = ref({
  github: extractUsername(user.value?.github_url, socialPrefixes.github),
  linkedin: extractUsername(user.value?.linkedin_url, socialPrefixes.linkedin),
  twitter: extractUsername(user.value?.twitter_url, socialPrefixes.twitter),
  website_url: user.value?.website_url || ''
})
const socialSaving = ref(false)
const socialMsg = ref('')

function buildSocialUrl(key: string, username: string): string {
  if (!username.trim()) return ''
  const prefix = socialPrefixes[key]
  if (!prefix) return username
  return prefix + username.trim().replace(/^@/, '')
}

async function saveSocials() {
  socialSaving.value = true
  socialMsg.value = ''
  try {
    await updateMe({
      github_url: buildSocialUrl('github', socialForm.value.github),
      linkedin_url: buildSocialUrl('linkedin', socialForm.value.linkedin),
      twitter_url: buildSocialUrl('twitter', socialForm.value.twitter),
      website_url: socialForm.value.website_url.trim()
    })
    socialMsg.value = 'Redes sociais atualizadas'
    setTimeout(() => {
      socialMsg.value = ''
    }, 3000)
  } catch {
    toast.add({ title: 'Erro ao salvar redes sociais', color: 'error' })
  } finally {
    socialSaving.value = false
  }
}
</script>

<template>
  <div class="min-h-screen bg-white/[0.02]">
    <div class="max-w-6xl mx-auto px-6 py-12">
      <NuxtLink
        to="/dashboard"
        class="inline-flex items-center gap-1.5 text-xs text-white/30 hover:text-white/60 transition-colors mb-4"
      >
        <UIcon
          name="i-lucide-arrow-left"
          class="w-3.5 h-3.5"
        />
        Voltar ao dashboard
      </NuxtLink>
      <h1 class="text-2xl font-bold tracking-tight text-white mb-8">
        Gerenciar conta
      </h1>

      <!-- Mobile tabs -->
      <div class="flex gap-2 overflow-x-auto pb-4 mb-6 lg:hidden scrollbar-none">
        <button
          v-for="s in sections"
          :key="s.key"
          class="flex items-center gap-2 shrink-0 px-3 py-2 rounded-lg text-xs font-bold transition-all whitespace-nowrap"
          :class="activeSection === s.key
            ? 'bg-white/[0.08] text-white'
            : 'text-white/40 hover:text-white/60 bg-white/[0.03]'"
          @click="activeSection = s.key"
        >
          <UIcon
            :name="s.icon"
            class="w-3.5 h-3.5 shrink-0"
          />
          {{ s.label }}
        </button>
        <button
          class="flex items-center gap-2 shrink-0 px-3 py-2 rounded-lg text-xs font-bold text-white/30 hover:text-white/50 bg-white/[0.03] transition-all whitespace-nowrap"
          @click="logout"
        >
          <UIcon
            name="i-lucide-log-out"
            class="w-3.5 h-3.5 shrink-0"
          />
          Sair
        </button>
      </div>

      <div class="flex gap-8">
        <!-- Side nav (desktop only) -->
        <nav class="hidden lg:block w-56 shrink-0">
          <div class="sticky top-20 flex flex-col gap-0.5">
            <button
              v-for="s in sections"
              :key="s.key"
              class="flex items-center gap-3 w-full px-3 py-2.5 rounded-lg text-left text-sm transition-all"
              :class="activeSection === s.key
                ? 'bg-white/[0.06] text-white font-bold'
                : 'text-white/40 hover:text-white/60 hover:bg-white/[0.03]'"
              @click="activeSection = s.key"
            >
              <UIcon
                :name="s.icon"
                class="w-4 h-4 shrink-0"
              />
              {{ s.label }}
            </button>

            <div class="border-t border-white/[0.08] my-3" />

            <button
              class="flex items-center gap-3 w-full px-3 py-2.5 rounded-lg text-left text-sm text-white/30 hover:text-white/50 hover:bg-white/[0.03] transition-all"
              @click="logout"
            >
              <UIcon
                name="i-lucide-log-out"
                class="w-4 h-4 shrink-0"
              />
              Sair da conta
            </button>
          </div>
        </nav>

        <!-- Content -->
        <div class="flex-1 min-w-0">
          <!-- Detalhes da conta -->
          <div v-if="activeSection === 'details'">
            <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-6">
              Detalhes da conta
            </p>

            <div class="p-6 ef-card ef-card-line mb-6">
              <div class="flex items-start gap-6">
                <!-- Avatar -->
                <div class="relative group shrink-0">
                  <div
                    class="w-20 h-20 rounded-full overflow-hidden bg-white/[0.06] flex items-center justify-center cursor-pointer"
                    @click="triggerAvatarUpload"
                  >
                    <img
                      v-if="user?.avatar_url"
                      :src="user.avatar_url"
                      alt="Avatar"
                      class="w-full h-full object-cover"
                    >
                    <UIcon
                      v-else
                      name="i-lucide-user"
                      class="w-8 h-8 text-white/20"
                    />
                    <div class="absolute inset-0 rounded-full bg-black/50 opacity-0 group-hover:opacity-100 flex items-center justify-center transition-opacity">
                      <UIcon
                        v-if="avatarLoading"
                        name="i-lucide-loader-2"
                        class="w-5 h-5 text-white animate-spin"
                      />
                      <UIcon
                        v-else
                        name="i-lucide-camera"
                        class="w-5 h-5 text-white/70"
                      />
                    </div>
                  </div>
                  <input
                    ref="avatarInput"
                    type="file"
                    accept="image/jpeg,image/png,image/webp,image/gif"
                    class="hidden"
                    @change="onAvatarChange"
                  >
                  <button
                    v-if="user?.avatar_url"
                    class="absolute -bottom-1 -right-1 w-6 h-6 rounded-full bg-white/[0.03] border border-[#2a2a2a] flex items-center justify-center hover:bg-red-500/20 hover:border-red-500/30 transition-colors"
                    @click.stop="onRemoveAvatar"
                  >
                    <UIcon
                      name="i-lucide-x"
                      class="w-3 h-3 text-white/40"
                    />
                  </button>
                </div>

                <div class="flex-1 min-w-0">
                  <div class="flex items-start justify-between">
                    <div>
                      <p class="text-lg font-bold text-white">
                        {{ user?.name }}
                      </p>
                      <p
                        v-if="user?.username"
                        class="text-sm text-white/30 font-mono mt-1"
                      >
                        @{{ user.username }}
                      </p>
                      <div class="flex items-center gap-4 mt-3">
                        <span class="text-[10.5px] font-bold tracking-widest uppercase text-white/45">
                          {{ roleLabel[user?.role || ''] || user?.role }}
                        </span>
                        <span
                          v-if="memberSince()"
                          class="text-[10.5px] text-white/30"
                        >
                          Membro desde {{ memberSince() }}
                        </span>
                      </div>
                    </div>
                    <NuxtLink
                      v-if="user?.username"
                      :to="`/u/${user.username}`"
                      class="text-xs font-medium text-white/40 hover:text-white/70 border border-white/[0.08] hover:border-white/[0.1] rounded-lg px-3 py-1.5 transition-colors"
                    >
                      Ver perfil público
                    </NuxtLink>
                  </div>
                  <p
                    v-if="avatarError"
                    class="text-xs text-red-400 mt-2"
                  >
                    {{ avatarError }}
                  </p>
                </div>
              </div>
            </div>

            <!-- Mudar email -->
            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-4">
                Mudar email
              </p>
              <div
                v-if="!editingEmail"
                class="flex items-center justify-between"
              >
                <p class="text-sm text-white/50">
                  {{ user?.email }}
                </p>
                <button
                  class="text-xs font-medium text-white/40 hover:text-white/70 border border-white/[0.08] hover:border-white/[0.1] rounded-lg px-3 py-1.5 transition-colors"
                  @click="startEditEmail"
                >
                  Alterar
                </button>
              </div>
              <form
                v-else
                class="flex flex-col gap-3 max-w-sm"
                @submit.prevent="submitEmail"
              >
                <UInput
                  v-model="emailForm"
                  type="email"
                  placeholder="Novo email"
                  size="sm"
                  autofocus
                />
                <div class="flex items-center gap-2">
                  <UButton
                    type="submit"
                    label="Salvar"
                    color="neutral"
                    variant="outline"
                    size="sm"
                    :loading="emailLoading"
                  />
                  <button
                    type="button"
                    class="text-xs text-white/30 hover:text-white/50"
                    @click="editingEmail = false"
                  >
                    Cancelar
                  </button>
                </div>
                <p
                  v-if="emailMsg"
                  class="text-xs text-green-400"
                >
                  {{ emailMsg }}
                </p>
                <p
                  v-if="emailError"
                  class="text-xs text-red-400"
                >
                  {{ emailError }}
                </p>
              </form>
            </div>

            <!-- Mudar senha via magic link -->
            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-2">
                Mudar senha
              </p>
              <p class="text-xs text-white/30 mb-4">
                Enviaremos um link de redefinição para seu email.
              </p>
              <div class="flex items-center gap-3">
                <UButton
                  label="Enviar link de redefinição"
                  color="neutral"
                  variant="outline"
                  size="sm"
                  :loading="passwordLoading"
                  @click="requestPasswordReset"
                />
                <p
                  v-if="passwordMsg"
                  class="text-xs text-green-400"
                >
                  {{ passwordMsg }}
                </p>
                <p
                  v-if="passwordError"
                  class="text-xs text-red-400"
                >
                  {{ passwordError }}
                </p>
              </div>
            </div>

            <!-- Redes sociais -->
            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-4">
                Redes sociais
              </p>
              <p class="text-xs text-white/30 mb-4">
                Links exibidos no seu perfil público.
              </p>
              <form
                class="flex flex-col gap-3 max-w-sm"
                @submit.prevent="saveSocials"
              >
                <div class="flex items-center gap-0">
                  <div class="flex items-center gap-1.5 px-2.5 py-1.5 rounded-l-md bg-white/[0.04] border border-r-0 border-white/[0.08] text-[11px] text-white/30 font-mono shrink-0">
                    <UIcon
                      name="i-lucide-github"
                      class="w-3.5 h-3.5"
                    />
                    github.com/
                  </div>
                  <UInput
                    v-model="socialForm.github"
                    placeholder="usuario"
                    size="sm"
                    class="flex-1"
                    :ui="{ base: 'rounded-l-none' }"
                  />
                </div>
                <div class="flex items-center gap-0">
                  <div class="flex items-center gap-1.5 px-2.5 py-1.5 rounded-l-md bg-white/[0.04] border border-r-0 border-white/[0.08] text-[11px] text-white/30 font-mono shrink-0">
                    <UIcon
                      name="i-lucide-linkedin"
                      class="w-3.5 h-3.5"
                    />
                    linkedin.com/in/
                  </div>
                  <UInput
                    v-model="socialForm.linkedin"
                    placeholder="usuario"
                    size="sm"
                    class="flex-1"
                    :ui="{ base: 'rounded-l-none' }"
                  />
                </div>
                <div class="flex items-center gap-0">
                  <div class="flex items-center gap-1.5 px-2.5 py-1.5 rounded-l-md bg-white/[0.04] border border-r-0 border-white/[0.08] text-[11px] text-white/30 font-mono shrink-0">
                    <UIcon
                      name="i-lucide-twitter"
                      class="w-3.5 h-3.5"
                    />
                    x.com/
                  </div>
                  <UInput
                    v-model="socialForm.twitter"
                    placeholder="usuario"
                    size="sm"
                    class="flex-1"
                    :ui="{ base: 'rounded-l-none' }"
                  />
                </div>
                <div class="flex items-center gap-2">
                  <UIcon
                    name="i-lucide-globe"
                    class="w-4 h-4 text-white/30 shrink-0"
                  />
                  <UInput
                    v-model="socialForm.website_url"
                    placeholder="https://seusite.com"
                    size="sm"
                    class="flex-1"
                  />
                </div>
                <div class="flex items-center gap-3">
                  <UButton
                    type="submit"
                    label="Salvar"
                    color="neutral"
                    variant="outline"
                    size="sm"
                    :loading="socialSaving"
                  />
                  <p
                    v-if="socialMsg"
                    class="text-xs text-green-400"
                  >
                    {{ socialMsg }}
                  </p>
                </div>
              </form>
            </div>

            <section v-if="certificates?.length">
              <p class="text-sm font-bold text-white mb-4">
                Certificados
              </p>
              <div class="flex flex-col gap-2">
                <div
                  v-for="cert in certificates"
                  :key="cert.code"
                  class="flex items-center justify-between p-4 ef-card ef-card-line"
                >
                  <div>
                    <p class="text-sm font-bold text-white">
                      {{ cert.learning_path?.title || 'Trilha' }}
                    </p>
                    <p class="text-xs text-white/30 font-mono mt-1">
                      {{ cert.code }}
                    </p>
                  </div>
                  <span class="text-xs text-white/30 tabular-nums">{{ formatDate(cert.issued_at) }}</span>
                </div>
              </div>
            </section>
          </div>

          <!-- Preferências -->
          <div v-if="activeSection === 'preferences'">
            <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-6">
              Preferências
            </p>

            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-4">
                Aparência
              </p>
              <div class="flex items-center justify-between p-3 border border-white/[0.08] rounded-lg">
                <div>
                  <p class="text-sm text-white/60">
                    Tema
                  </p>
                  <p class="text-xs text-white/25">
                    Escolha entre tema escuro ou claro.
                  </p>
                </div>
                <div class="flex gap-1">
                  <button
                    class="text-xs px-3 py-1.5 rounded border transition-all"
                    :class="user?.theme === 'dark'
                      ? 'bg-white/[0.08] text-white border-[#2a2a2a] font-bold'
                      : 'text-white/30 border-white/[0.08] hover:border-white/[0.1]'"
                    @click="togglePref('theme', 'dark')"
                  >
                    Dark
                  </button>
                  <button
                    class="text-xs px-3 py-1.5 rounded border transition-all"
                    :class="user?.theme === 'light'
                      ? 'bg-white/[0.08] text-white border-[#2a2a2a] font-bold'
                      : 'text-white/30 border-white/[0.08] hover:border-white/[0.1]'"
                    @click="togglePref('theme', 'light')"
                  >
                    Light
                  </button>
                </div>
              </div>
            </div>

            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-4">
                Notificações
              </p>
              <div class="flex flex-col gap-3">
                <div class="flex items-center justify-between p-3 border border-white/[0.08] rounded-lg">
                  <div>
                    <p class="text-sm text-white/60">
                      Email de progresso
                    </p>
                    <p class="text-xs text-white/25">
                      Resumo semanal do seu progresso.
                    </p>
                  </div>
                  <button
                    class="relative w-9 h-5 rounded-full transition-colors"
                    :class="user?.notify_progress ? 'bg-white/30' : 'bg-white/10'"
                    @click="togglePref('notify_progress', !user?.notify_progress)"
                  >
                    <span
                      class="absolute top-0.5 w-4 h-4 rounded-full bg-white transition-transform"
                      :class="user?.notify_progress ? 'left-[18px]' : 'left-0.5'"
                    />
                  </button>
                </div>
                <div class="flex items-center justify-between p-3 border border-white/[0.08] rounded-lg">
                  <div>
                    <p class="text-sm text-white/60">
                      Novos labs e trilhas
                    </p>
                    <p class="text-xs text-white/25">
                      Aviso quando houver conteúdo novo.
                    </p>
                  </div>
                  <button
                    class="relative w-9 h-5 rounded-full transition-colors"
                    :class="user?.notify_new_content ? 'bg-white/30' : 'bg-white/10'"
                    @click="togglePref('notify_new_content', !user?.notify_new_content)"
                  >
                    <span
                      class="absolute top-0.5 w-4 h-4 rounded-full bg-white transition-transform"
                      :class="user?.notify_new_content ? 'left-[18px]' : 'left-0.5'"
                    />
                  </button>
                </div>
              </div>
            </div>

            <div class="p-6 ef-card ef-card-line">
              <p class="text-sm font-bold text-white mb-4">
                Idioma
              </p>
              <div class="flex items-center justify-between p-3 border border-white/[0.08] rounded-lg">
                <div>
                  <p class="text-sm text-white/60">
                    Idioma da plataforma
                  </p>
                  <p class="text-xs text-white/25">
                    Muda o idioma da interface.
                  </p>
                </div>
                <div class="flex gap-1">
                  <button
                    class="text-xs px-3 py-1.5 rounded border transition-all"
                    :class="user?.locale === 'pt-BR'
                      ? 'bg-white/[0.08] text-white border-[#2a2a2a] font-bold'
                      : 'text-white/30 border-white/[0.08] hover:border-white/[0.1]'"
                    @click="togglePref('locale', 'pt-BR')"
                  >
                    PT-BR
                  </button>
                  <button
                    class="text-xs px-3 py-1.5 rounded border transition-all"
                    :class="user?.locale === 'en'
                      ? 'bg-white/[0.08] text-white border-[#2a2a2a] font-bold'
                      : 'text-white/30 border-white/[0.08] hover:border-white/[0.1]'"
                    @click="togglePref('locale', 'en')"
                  >
                    EN
                  </button>
                </div>
              </div>
            </div>
          </div>

          <!-- Assinatura -->
          <div v-if="activeSection === 'subscription'">
            <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-6">
              Assinatura
            </p>

            <div class="p-6 ef-card ef-card-line mb-6">
              <div class="flex items-center justify-between mb-4">
                <p class="text-sm font-bold text-white">
                  Plano atual
                </p>
                <span class="text-[10px] font-bold tracking-wider uppercase px-2.5 py-1 rounded bg-white/[0.04] text-white/40 border border-white/[0.08]">
                  Free
                </span>
              </div>
              <p class="text-sm text-white/40 mb-6">
                Acesso limitado a trilhas e labs gratuitos.
              </p>
              <div class="grid sm:grid-cols-2 gap-4">
                <div class="p-4 border border-white/[0.08] rounded-lg">
                  <p class="text-sm font-bold text-white mb-1">
                    Premium
                  </p>
                  <p class="text-xs text-white/30 mb-3">
                    Labs ilimitados, máquinas mais rápidas, acesso a todas as trilhas.
                  </p>
                  <button
                    disabled
                    class="text-xs font-bold text-white/30 px-3 py-1.5 rounded bg-white/[0.04] border border-white/[0.08] cursor-not-allowed"
                  >
                    Em breve
                  </button>
                </div>
                <div class="p-4 border border-white/[0.08] rounded-lg">
                  <p class="text-sm font-bold text-white mb-1">
                    Max
                  </p>
                  <p class="text-xs text-white/30 mb-3">
                    Tudo do Premium + mentoria, certificados avançados e prioridade em labs.
                  </p>
                  <button
                    disabled
                    class="text-xs font-bold text-white/30 px-3 py-1.5 rounded bg-white/[0.04] border border-white/[0.08] cursor-not-allowed"
                  >
                    Em breve
                  </button>
                </div>
              </div>
            </div>

            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-2">
                Histórico de cobrança
              </p>
              <p class="text-xs text-white/30">
                Nenhuma cobrança registrada.
              </p>
            </div>

            <div class="p-6 ef-card ef-card-line">
              <p class="text-sm font-bold text-white mb-2">
                Vouchers
              </p>
              <p class="text-xs text-white/30 mb-4">
                Resgate vouchers para estender seu acesso ou compartilhe com outros.
              </p>
              <form
                class="flex gap-2 max-w-sm"
                @submit.prevent="redeemVoucher"
              >
                <UInput
                  v-model="voucherCode"
                  placeholder="Código do voucher"
                  size="sm"
                  class="flex-1"
                />
                <UButton
                  type="submit"
                  label="Resgatar"
                  color="neutral"
                  variant="outline"
                  size="sm"
                />
              </form>
              <p
                v-if="voucherMsg"
                class="text-xs text-green-400 mt-2"
              >
                {{ voucherMsg }}
              </p>
              <p
                v-if="voucherError"
                class="text-xs text-red-400 mt-2"
              >
                {{ voucherError }}
              </p>
            </div>
          </div>

          <!-- Times CTF -->
          <div v-if="activeSection === 'ctf'">
            <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-6">
              Times CTF
            </p>

            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-2">
                Seus times
              </p>
              <p class="text-xs text-white/30 mb-6">
                Crie ou entre em times para competir em CTFs juntos.
              </p>
              <div class="p-8 border border-dashed border-white/[0.08] rounded-lg flex flex-col items-center gap-3">
                <UIcon
                  name="i-lucide-users"
                  class="w-8 h-8 text-white/15"
                />
                <p class="text-sm text-white/30">
                  Você não faz parte de nenhum time.
                </p>
                <button
                  disabled
                  class="text-xs font-bold text-white/30 px-4 py-2 rounded-lg bg-white/[0.04] border border-white/[0.08] cursor-not-allowed"
                >
                  Criar time - Em breve
                </button>
              </div>
            </div>

            <div class="p-6 ef-card ef-card-line">
              <p class="text-sm font-bold text-white mb-2">
                Convites
              </p>
              <p class="text-xs text-white/30">
                Nenhum convite pendente.
              </p>
            </div>
          </div>

          <!-- Desenvolver rooms -->
          <div v-if="activeSection === 'rooms'">
            <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-6">
              Desenvolver rooms
            </p>

            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-2">
                Suas rooms
              </p>
              <p class="text-xs text-white/30 mb-6">
                Crie rooms com desafios, máquinas e perguntas para a comunidade.
              </p>
              <div class="p-8 border border-dashed border-white/[0.08] rounded-lg flex flex-col items-center gap-3">
                <UIcon
                  name="i-lucide-box"
                  class="w-8 h-8 text-white/15"
                />
                <p class="text-sm text-white/30">
                  Você ainda não criou nenhuma room.
                </p>
                <button
                  disabled
                  class="text-xs font-bold text-white/30 px-4 py-2 rounded-lg bg-white/[0.04] border border-white/[0.08] cursor-not-allowed"
                >
                  Criar room - Em breve
                </button>
              </div>
            </div>

            <div class="p-6 ef-card ef-card-line">
              <p class="text-sm font-bold text-white mb-4">
                Como funciona
              </p>
              <div class="flex flex-col gap-2">
                <div class="flex items-start gap-3">
                  <span class="text-xs font-mono text-white/20 mt-0.5 w-4 shrink-0">1.</span>
                  <p class="text-sm text-white/40">
                    Defina o cenário, objetivo e dificuldade da room.
                  </p>
                </div>
                <div class="flex items-start gap-3">
                  <span class="text-xs font-mono text-white/20 mt-0.5 w-4 shrink-0">2.</span>
                  <p class="text-sm text-white/40">
                    Configure as máquinas, serviços e vulnerabilidades.
                  </p>
                </div>
                <div class="flex items-start gap-3">
                  <span class="text-xs font-mono text-white/20 mt-0.5 w-4 shrink-0">3.</span>
                  <p class="text-sm text-white/40">
                    Adicione perguntas, hints e flags de validação.
                  </p>
                </div>
                <div class="flex items-start gap-3">
                  <span class="text-xs font-mono text-white/20 mt-0.5 w-4 shrink-0">4.</span>
                  <p class="text-sm text-white/40">
                    Publique e acompanhe métricas de completude.
                  </p>
                </div>
              </div>
            </div>
          </div>

          <!-- VMs e VPN -->
          <div v-if="activeSection === 'vm-vpn'">
            <p class="text-xs font-bold tracking-widest uppercase text-white/30 mb-6">
              Máquinas virtuais e VPN
            </p>

            <!-- VPN Config -->
            <div class="p-6 ef-card ef-card-line mb-6">
              <div class="flex items-center justify-between mb-4">
                <div class="flex items-center gap-3">
                  <UIcon
                    name="i-lucide-shield"
                    class="w-4 h-4 text-white/40"
                  />
                  <p class="text-sm font-bold text-white">
                    Configuração VPN
                  </p>
                </div>
                <span
                  v-if="vpnConfig"
                  class="flex items-center gap-1.5 text-[10px] font-bold tracking-widest uppercase text-emerald-400/70"
                >
                  <span class="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
                  Configurada
                </span>
              </div>

              <!-- Loading -->
              <div
                v-if="vpnLoading"
                class="flex items-center justify-center py-8"
              >
                <UIcon
                  name="i-lucide-loader-2"
                  class="w-5 h-5 animate-spin text-white/20"
                />
              </div>

              <!-- Not configured -->
              <div v-else-if="!vpnConfig">
                <p class="text-xs text-white/30 mb-4">
                  A VPN conecta sua máquina à rede de laboratórios via WireGuard, você recebe um IP privado e acesso direto aos targets isolados.
                </p>
                <button
                  :disabled="vpnSetupLoading"
                  class="flex items-center gap-2 px-5 py-2.5 rounded-lg bg-emerald-500 text-black font-bold text-xs transition-all hover:bg-emerald-400 disabled:opacity-50"
                  @click="setupVpn"
                >
                  <UIcon
                    v-if="vpnSetupLoading"
                    name="i-lucide-loader-2"
                    class="w-3.5 h-3.5 animate-spin"
                  />
                  <UIcon
                    v-else
                    name="i-lucide-key-round"
                    class="w-3.5 h-3.5"
                  />
                  {{ vpnSetupLoading ? 'Gerando chaves...' : 'Gerar configuração VPN' }}
                </button>
              </div>

              <!-- Configured -->
              <div v-else>
                <div class="grid grid-cols-2 gap-3 mb-4">
                  <div class="p-3 rounded-lg bg-white/[0.03] border border-white/[0.06]">
                    <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                      Seu IP
                    </p>
                    <p class="text-sm font-mono font-bold text-white">
                      {{ vpnConfig.assigned_ip }}
                    </p>
                  </div>
                  <div class="p-3 rounded-lg bg-white/[0.03] border border-white/[0.06]">
                    <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                      Servidor
                    </p>
                    <p class="text-sm font-mono font-bold text-white">
                      labs.effront.gg
                    </p>
                  </div>
                </div>
                <div class="flex items-center gap-2">
                  <button
                    class="flex items-center gap-2 px-4 py-2 rounded-lg bg-white text-black font-bold text-xs transition-all hover:bg-white/90"
                    @click="downloadConfig"
                  >
                    <UIcon
                      name="i-lucide-download"
                      class="w-3.5 h-3.5"
                    />
                    Baixar effront-labs.conf
                  </button>
                  <button
                    :disabled="vpnSetupLoading"
                    class="flex items-center gap-2 px-4 py-2 rounded-lg border border-white/[0.08] text-xs font-bold text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-all disabled:opacity-50"
                    @click="regenerateVpn"
                  >
                    <UIcon
                      v-if="vpnSetupLoading"
                      name="i-lucide-loader-2"
                      class="w-3.5 h-3.5 animate-spin"
                    />
                    <UIcon
                      v-else
                      name="i-lucide-refresh-cw"
                      class="w-3.5 h-3.5"
                    />
                    Regenerar chaves
                  </button>
                </div>
              </div>
            </div>

            <!-- OS Instructions (only when configured) -->
            <div
              v-if="vpnConfig && !vpnLoading"
              class="p-6 ef-card ef-card-line mb-6"
            >
              <p class="text-sm font-bold text-white mb-4">
                Instruções de instalação
              </p>
              <div class="flex items-center gap-1 p-1 rounded-lg bg-white/[0.03] border border-white/[0.06] mb-4 w-fit">
                <button
                  v-for="tab in [
                    { key: 'linux' as const, label: 'Linux', icon: 'i-lucide-terminal' },
                    { key: 'windows' as const, label: 'Windows', icon: 'i-lucide-monitor' },
                    { key: 'macos' as const, label: 'macOS', icon: 'i-lucide-laptop' }
                  ]"
                  :key="tab.key"
                  class="flex items-center gap-1.5 px-3 py-1.5 rounded-md text-xs font-bold transition-all"
                  :class="vpnTab === tab.key
                    ? 'bg-white/[0.08] text-white'
                    : 'text-white/35 hover:text-white/60'"
                  @click="vpnTab = tab.key"
                >
                  <UIcon
                    :name="tab.icon"
                    class="w-3 h-3"
                  />
                  {{ tab.label }}
                </button>
              </div>

              <div class="space-y-2">
                <div
                  v-for="(step, i) in (vpnTab === 'linux' ? [
                    { cmd: 'sudo apt install wireguard', desc: 'Instale o WireGuard (Debian/Ubuntu) ou sudo pacman -S wireguard-tools (Arch)' },
                    { cmd: 'sudo cp effront-labs.conf /etc/wireguard/', desc: 'Copie a configuração para o diretório do WireGuard' },
                    { cmd: 'sudo wg-quick up effront-labs', desc: 'Ative a conexão' },
                    { cmd: 'ping 10.13.0.1', desc: 'Teste a conexão com o gateway' }
                  ] : vpnTab === 'windows' ? [
                    { cmd: 'wireguard.com/install', desc: 'Baixe e instale o WireGuard para Windows' },
                    { cmd: 'Import tunnel(s) from file', desc: 'No app, importe o arquivo effront-labs.conf' },
                    { cmd: 'Activate', desc: 'Clique em Activate no tunnel importado' },
                    { cmd: 'ping 10.13.0.1', desc: 'Teste no PowerShell' }
                  ] : [
                    { cmd: 'brew install wireguard-tools', desc: 'Instale via Homebrew, ou baixe na App Store' },
                    { cmd: 'Import tunnel(s) from file', desc: 'No app, importe effront-labs.conf' },
                    { cmd: 'Activate', desc: 'Clique em Activate ou: sudo wg-quick up effront-labs' },
                    { cmd: 'ping 10.13.0.1', desc: 'Teste no Terminal' }
                  ])"
                  :key="i"
                  class="flex items-start gap-3 p-3 rounded-lg border border-white/[0.04]"
                >
                  <span class="w-5 h-5 rounded-full bg-white/[0.06] flex items-center justify-center text-[10px] font-bold text-white/30 shrink-0 mt-0.5">{{ i + 1 }}</span>
                  <div class="min-w-0">
                    <p class="text-xs font-mono text-white/60 mb-0.5">
                      {{ step.cmd }}
                    </p>
                    <p class="text-[11px] text-white/25">
                      {{ step.desc }}
                    </p>
                  </div>
                </div>
              </div>
            </div>

            <!-- Bullet VPN client -->
            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-2">
                Clientes VPN
              </p>
              <p class="text-xs text-white/30 mb-4">
                Use o Bullet VPN para configuração automática, ou importe o .conf no WireGuard nativo.
              </p>
              <div class="grid sm:grid-cols-2 gap-3">
                <NuxtLink
                  to="/ferramentas/bullet-vpn"
                  class="p-4 border border-white/[0.08] rounded-lg hover:border-white/[0.1] transition-colors block"
                >
                  <div class="flex items-center gap-2 mb-1.5">
                    <UIcon
                      name="i-lucide-shield-check"
                      class="w-4 h-4 text-white/40"
                    />
                    <p class="text-sm font-bold text-white">Bullet VPN</p>
                  </div>
                  <p class="text-xs text-white/30">App desktop com importação automática do perfil</p>
                </NuxtLink>
                <a
                  href="https://www.wireguard.com/install/"
                  target="_blank"
                  rel="noopener"
                  class="p-4 border border-white/[0.08] rounded-lg hover:border-white/[0.1] transition-colors block"
                >
                  <div class="flex items-center gap-2 mb-1.5">
                    <UIcon
                      name="i-lucide-terminal"
                      class="w-4 h-4 text-white/40"
                    />
                    <p class="text-sm font-bold text-white">WireGuard</p>
                  </div>
                  <p class="text-xs text-white/30">Client oficial para Windows, macOS e Linux</p>
                </a>
              </div>
            </div>

            <!-- VM Region -->
            <div class="p-6 ef-card ef-card-line mb-6">
              <p class="text-sm font-bold text-white mb-2">
                Região da máquina virtual
              </p>
              <p class="text-xs text-white/30 mb-4">
                Selecione a região mais próxima para menor latência.
              </p>
              <div class="flex flex-col gap-2">
                <button
                  v-for="r in vmRegions"
                  :key="r.value"
                  class="flex items-center gap-3 p-3 border rounded-lg transition-all"
                  :class="user?.vm_region === r.value
                    ? 'border-[#2a2a2a] bg-white/[0.04]'
                    : 'border-white/[0.08] hover:border-white/[0.1]'"
                  @click="setVmRegion(r.value)"
                >
                  <span
                    class="w-3 h-3 rounded-full border-2 shrink-0 transition-colors"
                    :class="user?.vm_region === r.value
                      ? 'border-white bg-white'
                      : 'border-white/20'"
                  />
                  <span
                    class="text-sm"
                    :class="user?.vm_region === r.value ? 'text-white' : 'text-white/50'"
                  >
                    {{ r.label }}
                  </span>
                  <span
                    v-if="saving === 'vm_region' && user?.vm_region === r.value"
                    class="ml-auto text-[10px] text-white/30"
                  >
                    Salvando...
                  </span>
                </button>
              </div>
            </div>

            <!-- Persistence -->
            <div class="p-6 ef-card ef-card-line">
              <p class="text-sm font-bold text-white mb-2">
                Persistência
              </p>
              <p class="text-xs text-white/30 mb-3">
                Salve seu progresso e retome de onde parou, aplica-se à próxima sessão.
              </p>
              <div class="flex items-center gap-3">
                <button
                  class="relative w-9 h-5 rounded-full transition-colors"
                  :class="user?.vm_persistence ? 'bg-white/30' : 'bg-white/10'"
                  @click="togglePref('vm_persistence', !user?.vm_persistence)"
                >
                  <span
                    class="absolute top-0.5 w-4 h-4 rounded-full bg-white transition-transform"
                    :class="user?.vm_persistence ? 'left-[18px]' : 'left-0.5'"
                  />
                </button>
                <span
                  class="text-xs"
                  :class="user?.vm_persistence ? 'text-white/60' : 'text-white/30'"
                >
                  {{ user?.vm_persistence ? 'Persistência ativada' : 'Persistência desativada' }}
                </span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
