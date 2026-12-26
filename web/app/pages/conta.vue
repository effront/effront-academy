<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { user, logout, updateMe, sendPasswordReset, updateEmail, uploadAvatar, removeAvatar } = useAuth()

const avatarLoading = ref(false)
const avatarError = ref('')
const avatarInput = ref<HTMLInputElement | null>(null)

const hatColorFilters = new Map<string, string>([
  ['red', 'none'],
  ['black', 'invert(1) saturate(0) brightness(0.45) contrast(8)'],
  ['white', 'grayscale(1) brightness(100)'],
  ['grey', 'grayscale(1) brightness(2.2)']
])

const accountHatFilter = computed(() => {
  const color = user.value?.tier === 'complete' ? (user.value?.hat_color ?? 'white') : 'white'
  return hatColorFilters.get(color) ?? 'none'
})

const hatColorOptions = [
  { value: 'white', label: 'Branco', bg: 'bg-white', border: 'border-white/40' },
  { value: 'black', label: 'Preto', bg: 'bg-black', border: 'border-white/20' },
  { value: 'grey', label: 'Cinza', bg: 'bg-neutral-500', border: 'border-neutral-400/40' },
  { value: 'red', label: 'Vermelho', bg: 'bg-red-500', border: 'border-red-400/40' }
]

const hatSaving = ref(false)

async function setHatColor(color: string) {
  if (user.value?.tier !== 'complete') return
  hatSaving.value = true
  try {
    await updateMe({ hat_color: color })
  } finally {
    hatSaving.value = false
  }
}

const bannerOptions = [
  { value: 'cyber-map', label: 'Cyber Map', src: '/banners/cyber-map.webp' }
]

const bannerSaving = ref(false)

async function setBanner(banner: string) {
  bannerSaving.value = true
  try {
    await updateMe({ profile_banner: banner })
  } finally {
    bannerSaving.value = false
  }
}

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

// Profile editing
const editingProfile = ref(false)
const profileForm = ref({ name: '', username: '', bio: '' })
const profileSaving = ref(false)

function startEditProfile() {
  profileForm.value = {
    name: user.value?.name ?? '',
    username: user.value?.username ?? '',
    bio: user.value?.bio ?? ''
  }
  editingProfile.value = true
}

async function saveProfile() {
  if (!profileForm.value.name.trim()) {
    toast.add({ title: 'Nome não pode ser vazio', color: 'error' })
    return
  }
  profileSaving.value = true
  try {
    await updateMe({
      name: profileForm.value.name.trim(),
      username: profileForm.value.username.trim(),
      bio: profileForm.value.bio.trim()
    })
    editingProfile.value = false
    toast.add({ title: 'Perfil atualizado', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>>
    toast.add({ title: err?.data?.error?.message ?? 'Erro ao salvar perfil', color: 'error' })
  } finally {
    profileSaving.value = false
  }
}

const { data: certificates } = useAsyncData('profile-certs', () =>
  $api<Array<{ code: string, issued_at: string, learning_path?: { title: string } }>>('/v1/certificates'),
{ default: () => [], server: false })

// Exam certifications (ECWP etc)
interface ExamCertification {
  hashid: string
  code: string
  abbreviation: string
  certification_title: string
  issued_at: string
  score: number | null
}

const { data: examCerts } = useAsyncData('profile-exam-certs', () =>
  $api<ExamCertification[]>('/v1/certifications/mine').catch(() => []),
{ default: () => [], server: false })

const totalCertCount = computed(() =>
  (certificates.value?.length ?? 0) + (examCerts.value?.length ?? 0)
)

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
  loadSubscription()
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
  admin: 'Administrador',
  moderator: 'Moderador',
  support: 'Suporte'
}

// Grouped navigation
interface NavItem {
  key: string
  label: string
  icon: string
}

interface NavGroup {
  label: string
  items: NavItem[]
}

const navGroups: NavGroup[] = [
  {
    label: 'Perfil',
    items: [
      { key: 'personal', label: 'Dados pessoais', icon: 'i-lucide-user' },
      { key: 'customize', label: 'Personalizar', icon: 'i-lucide-palette' },
      { key: 'social', label: 'Redes sociais', icon: 'i-lucide-share-2' }
    ]
  },
  {
    label: 'Conta',
    items: [
      { key: 'subscription', label: 'Assinatura', icon: 'i-lucide-credit-card' },
      { key: 'security', label: 'Segurança', icon: 'i-lucide-shield' }
    ]
  },
  {
    label: 'Configurações',
    items: [
      { key: 'preferences', label: 'Preferências', icon: 'i-lucide-sliders-horizontal' },
      { key: 'vpn', label: 'VPN', icon: 'i-lucide-server' }
    ]
  },
  {
    label: 'Comunidade',
    items: [
      { key: 'ctf', label: 'Times CTF', icon: 'i-lucide-swords' },
      { key: 'rooms', label: 'Desenvolver rooms', icon: 'i-lucide-box' }
    ]
  }
]

const allNavItems = navGroups.flatMap(g => g.items)

// Legacy tab mapping for backward compatibility
const legacyTabMap: Record<string, string> = {
  'details': 'personal',
  'vm-vpn': 'vpn'
}

function resolveTab(tab: string | undefined | null): string {
  if (!tab) return 'personal'
  if (legacyTabMap[tab]) return legacyTabMap[tab]
  if (allNavItems.some(s => s.key === tab)) return tab
  return 'personal'
}

const route = useRoute()
const activeSection = ref(resolveTab(route.query.tab as string))

watch(() => route.query.tab, (tab) => {
  activeSection.value = resolveTab(tab as string)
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

// Subscription
interface SubscriptionData {
  tier: string
  entitlement: {
    id: string
    tier: string
    starts_at: string
    expires_at: string | null
    source: string
    active: boolean
  } | null
}

const subscription = ref<SubscriptionData | null>(null)
const subscriptionLoading = ref(false)

const tierLabels = new Map<string, string>([
  ['free', 'Gratuito'],
  ['essential', 'Premium'],
  ['complete', 'Max']
])

function tierLabel(tier: string): string {
  return tierLabels.get(tier) ?? tier
}

function daysUntilExpiry(): number | null {
  const expires = subscription.value?.entitlement?.expires_at
  if (!expires) return null
  const diff = new Date(expires).getTime() - Date.now()
  return Math.max(0, Math.ceil(diff / (1000 * 60 * 60 * 24)))
}

async function loadSubscription() {
  subscriptionLoading.value = true
  try {
    subscription.value = await $api<SubscriptionData>('/v1/subscription')
  } catch {
    subscription.value = null
  } finally {
    subscriptionLoading.value = false
  }
}

const currentTier = computed(() => subscription.value?.tier ?? user.value?.tier ?? 'free')

// Voucher
const showVoucherForm = ref(false)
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
  voucherError.value = 'Sistema de vouchers em implementação.'
}

// Social links
const socialPrefixes: { [K in 'github' | 'linkedin' | 'twitter' | 'youtube' | 'reddit']: string } = {
  github: 'https://github.com/',
  linkedin: 'https://linkedin.com/in/',
  twitter: 'https://x.com/',
  youtube: 'https://youtube.com/@',
  reddit: 'https://reddit.com/u/'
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
  youtube: extractUsername(user.value?.youtube_url, socialPrefixes.youtube),
  reddit: extractUsername(user.value?.reddit_url, socialPrefixes.reddit),
  website_url: user.value?.website_url || ''
})
const socialSaving = ref(false)
const socialMsg = ref('')

function buildSocialUrl(key: keyof typeof socialPrefixes, username: string): string {
  if (!username.trim()) return ''
  return socialPrefixes[key] + username.trim().replace(/^@/, '')
}

async function saveSocials() {
  socialSaving.value = true
  socialMsg.value = ''
  try {
    await updateMe({
      github_url: buildSocialUrl('github', socialForm.value.github),
      linkedin_url: buildSocialUrl('linkedin', socialForm.value.linkedin),
      twitter_url: buildSocialUrl('twitter', socialForm.value.twitter),
      youtube_url: buildSocialUrl('youtube', socialForm.value.youtube),
      reddit_url: buildSocialUrl('reddit', socialForm.value.reddit),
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

      <!-- Mobile: horizontal scrollable pill strip -->
      <div class="flex gap-2 overflow-x-auto pb-4 mb-6 lg:hidden scrollbar-none">
        <button
          v-for="item in allNavItems"
          :key="item.key"
          class="flex items-center gap-2 shrink-0 px-3.5 py-2 rounded-full text-xs font-bold transition-all whitespace-nowrap"
          :class="activeSection === item.key
            ? 'bg-white/[0.10] text-white'
            : 'text-white/40 hover:text-white/60 bg-white/[0.03]'"
          @click="activeSection = item.key"
        >
          <UIcon
            :name="item.icon"
            class="w-3.5 h-3.5 shrink-0"
          />
          {{ item.label }}
        </button>
        <button
          class="flex items-center gap-2 shrink-0 px-3.5 py-2 rounded-full text-xs font-bold text-white/30 hover:text-white/50 bg-white/[0.03] transition-all whitespace-nowrap"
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
        <!-- Desktop sidebar -->
        <nav class="hidden lg:block w-56 shrink-0">
          <div class="sticky top-20 flex flex-col gap-6">
            <div
              v-for="group in navGroups"
              :key="group.label"
            >
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 px-3 mb-2">
                {{ group.label }}
              </p>
              <div class="flex flex-col gap-0.5">
                <button
                  v-for="item in group.items"
                  :key="item.key"
                  class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-left text-sm transition-all"
                  :class="activeSection === item.key
                    ? 'bg-white/[0.06] text-white font-bold'
                    : 'text-white/40 hover:text-white/60 hover:bg-white/[0.03]'"
                  @click="activeSection = item.key"
                >
                  <UIcon
                    :name="item.icon"
                    class="w-4 h-4 shrink-0"
                  />
                  {{ item.label }}
                </button>
              </div>
            </div>

            <div class="border-t border-white/[0.08] pt-3">
              <button
                class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-left text-sm text-white/30 hover:text-white/50 hover:bg-white/[0.03] transition-all"
                @click="logout"
              >
                <UIcon
                  name="i-lucide-log-out"
                  class="w-4 h-4 shrink-0"
                />
                Sair da conta
              </button>
            </div>
          </div>
        </nav>

        <!-- Content area -->
        <div class="flex-1 min-w-0 space-y-6">
          <!-- ==================== DADOS PESSOAIS ==================== -->
          <template v-if="activeSection === 'personal'">
            <!-- Card principal com avatar + info -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <div class="flex items-center justify-between">
                  <div>
                    <p class="text-sm font-bold text-white">
                      Dados pessoais
                    </p>
                    <p class="text-xs text-white/30 mt-1">
                      Informações exibidas no seu perfil e na plataforma
                    </p>
                  </div>
                  <NuxtLink
                    v-if="user?.username"
                    :to="`/u/${user.username}`"
                    class="text-xs font-medium text-white/40 hover:text-white/70 border border-white/[0.08] hover:border-white/[0.1] rounded-lg px-3 py-1.5 transition-colors"
                  >
                    Ver perfil público
                  </NuxtLink>
                </div>
              </div>
              <div class="p-6">
                <div class="flex items-start gap-5">
                  <!-- Avatar + hat -->
                  <div class="flex flex-col items-center shrink-0 gap-2">
                    <div class="relative group">
                      <div
                        :class="[
                          'w-16 h-16 rounded-full overflow-hidden bg-white/[0.06] flex items-center justify-center cursor-pointer border-2',
                          (user?.tier === 'complete' || user?.tier === 'essential') ? 'border-red-500/60 shadow-[0_0_12px_rgba(239,68,68,0.15)]' : 'border-transparent'
                        ]"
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
                          class="w-7 h-7 text-white/20"
                        />
                        <div class="absolute inset-0 rounded-full bg-black/50 opacity-0 group-hover:opacity-100 flex items-center justify-center transition-opacity">
                          <UIcon
                            v-if="avatarLoading"
                            name="i-lucide-loader-2"
                            class="w-4 h-4 text-white animate-spin"
                          />
                          <UIcon
                            v-else
                            name="i-lucide-camera"
                            class="w-4 h-4 text-white/70"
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
                        v-if="user?.avatar_url && !avatarLoading"
                        class="absolute -bottom-1 -right-1 w-5 h-5 rounded-full bg-red-500/80 hover:bg-red-500 flex items-center justify-center transition-colors opacity-0 group-hover:opacity-100"
                        title="Remover avatar"
                        @click.stop="onRemoveAvatar"
                      >
                        <UIcon
                          name="i-lucide-x"
                          class="w-3 h-3 text-white"
                        />
                      </button>
                      <img
                        v-if="user?.tier === 'complete' || user?.tier === 'essential'"
                        src="/badges/red-hat.webp"
                        alt="Assinante"
                        class="absolute -top-7 -right-4 w-16 h-16 object-contain drop-shadow-lg pointer-events-none"
                        :style="{ transform: 'rotate(15deg)', filter: accountHatFilter }"
                      >
                    </div>
                    <!-- Hat color picker (Max only) -->
                    <div
                      v-if="user?.tier === 'complete'"
                      class="flex items-center gap-1 justify-center"
                    >
                      <button
                        v-for="opt in hatColorOptions"
                        :key="opt.value"
                        :title="opt.label"
                        :class="[
                          'w-4 h-4 rounded-full border transition-all',
                          opt.bg,
                          user?.hat_color === opt.value ? 'ring-2 ring-white/40 ring-offset-1 ring-offset-[#0a0a0a] scale-110' : opt.border,
                          hatSaving ? 'opacity-50 cursor-wait' : 'cursor-pointer hover:scale-110'
                        ]"
                        :disabled="hatSaving"
                        @click="setHatColor(opt.value)"
                      />
                    </div>
                  </div>

                  <!-- Info ou form -->
                  <div class="flex-1 min-w-0">
                    <!-- Modo visualização -->
                    <div v-if="!editingProfile">
                      <p class="text-lg font-bold text-white privacy-sensitive">
                        {{ user?.name }}
                      </p>
                      <p
                        v-if="user?.username"
                        class="text-sm text-white/30 font-mono mt-0.5 privacy-sensitive"
                      >
                        @{{ user.username }}
                      </p>
                      <p
                        v-if="user?.bio"
                        class="text-sm text-white/40 mt-2"
                      >
                        {{ user.bio }}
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
                      <button
                        class="mt-4 text-xs font-medium text-white/40 hover:text-white/70 border border-white/[0.08] hover:border-white/[0.1] rounded-lg px-3 py-1.5 transition-colors"
                        @click="startEditProfile"
                      >
                        Editar perfil
                      </button>
                    </div>

                    <!-- Modo edição -->
                    <form
                      v-else
                      class="flex flex-col gap-3 max-w-md"
                      @submit.prevent="saveProfile"
                    >
                      <div>
                        <label class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1 block">Nome</label>
                        <UInput
                          v-model="profileForm.name"
                          placeholder="Seu nome"
                          size="sm"
                          autofocus
                        />
                      </div>
                      <div>
                        <label class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1 block">Username</label>
                        <UInput
                          v-model="profileForm.username"
                          placeholder="username"
                          size="sm"
                        />
                      </div>
                      <div>
                        <label class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1 block">Bio</label>
                        <UTextarea
                          v-model="profileForm.bio"
                          placeholder="Fale um pouco sobre você"
                          size="sm"
                          :rows="5"
                          :maxlength="200"
                        />
                        <p class="text-[10px] text-white/20 mt-1 text-right">
                          {{ profileForm.bio.length }}/200
                        </p>
                      </div>
                      <div class="flex items-center gap-2">
                        <UButton
                          type="submit"
                          label="Salvar"
                          color="neutral"
                          variant="outline"
                          size="sm"
                          :loading="profileSaving"
                        />
                        <button
                          type="button"
                          class="text-xs text-white/30 hover:text-white/50"
                          @click="editingProfile = false"
                        >
                          Cancelar
                        </button>
                      </div>
                    </form>
                  </div>
                </div>
                <p
                  v-if="avatarError"
                  class="text-xs text-red-400 mt-3"
                >
                  {{ avatarError }}
                </p>
              </div>
            </div>

            <!-- Estatísticas rápidas -->
            <div class="grid grid-cols-2 sm:grid-cols-4 gap-3">
              <div class="p-4 rounded-xl border border-white/[0.06] bg-white/[0.02]">
                <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                  Streak
                </p>
                <p class="text-lg font-bold text-white tabular-nums">
                  {{ user?.current_streak ?? 0 }}
                  <span class="text-xs text-white/20 font-normal">dias</span>
                </p>
              </div>
              <div class="p-4 rounded-xl border border-white/[0.06] bg-white/[0.02]">
                <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                  Maior streak
                </p>
                <p class="text-lg font-bold text-white tabular-nums">
                  {{ user?.longest_streak ?? 0 }}
                  <span class="text-xs text-white/20 font-normal">dias</span>
                </p>
              </div>
              <div class="p-4 rounded-xl border border-white/[0.06] bg-white/[0.02]">
                <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                  Plano
                </p>
                <p class="text-lg font-bold text-white">
                  {{ tierLabel(user?.tier ?? 'free') }}
                </p>
              </div>
              <div class="p-4 rounded-xl border border-white/[0.06] bg-white/[0.02]">
                <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-1">
                  Certificados
                </p>
                <p class="text-lg font-bold text-white tabular-nums">
                  {{ totalCertCount }}
                </p>
              </div>
            </div>

            <!-- Certificacoes de exame (ECWP) -->
            <div
              v-if="examCerts?.length"
              class="rounded-xl overflow-hidden"
              style="background: radial-gradient(120% 85% at 12% 0%, rgba(245,158,11,0.06), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(245,158,11,0.15);"
            >
              <div class="px-6 py-4 border-b border-amber-500/10">
                <div class="flex items-center gap-2">
                  <UIcon
                    name="i-lucide-shield-check"
                    class="w-4 h-4 text-amber-400"
                  />
                  <p class="text-sm font-bold text-white">
                    Certificacoes profissionais
                  </p>
                </div>
                <p class="text-xs text-white/30 mt-1">
                  Certificacoes obtidas por aprovacao em exame prático
                </p>
              </div>
              <div class="p-6">
                <div class="flex flex-col gap-3">
                  <NuxtLink
                    v-for="ec in examCerts"
                    :key="ec.hashid"
                    :to="`/certificados/${ec.code}`"
                    class="flex items-center gap-4 p-4 rounded-lg border border-amber-500/15 bg-amber-500/[0.03] hover:bg-amber-500/[0.06] transition-colors"
                  >
                    <div class="w-10 h-10 rounded-lg bg-amber-500/10 border border-amber-500/20 flex items-center justify-center shrink-0">
                      <UIcon
                        name="i-lucide-shield-check"
                        class="w-5 h-5 text-amber-400"
                      />
                    </div>
                    <div class="flex-1 min-w-0">
                      <div class="flex items-center gap-2">
                        <p class="text-sm font-bold text-white">
                          {{ ec.certification_title }}
                        </p>
                        <span class="text-[10px] font-bold tracking-widest uppercase text-amber-400 px-1.5 py-0.5 rounded bg-amber-500/10">
                          {{ ec.abbreviation }}
                        </span>
                      </div>
                      <div class="flex items-center gap-3 mt-1">
                        <span class="text-xs text-white/30 font-mono">{{ ec.code }}</span>
                        <span
                          v-if="ec.score !== null && ec.score !== undefined"
                          class="text-xs text-white/30 tabular-nums"
                        >Nota: {{ ec.score }}/100</span>
                      </div>
                    </div>
                    <span class="text-xs text-white/30 tabular-nums shrink-0">{{ formatDate(ec.issued_at) }}</span>
                  </NuxtLink>
                </div>
              </div>
            </div>

            <!-- Certificados de trilha -->
            <div
              v-if="certificates?.length"
              class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden"
            >
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <div class="flex items-center gap-2">
                  <UIcon
                    name="i-lucide-book-check"
                    class="w-4 h-4 text-white/30"
                  />
                  <p class="text-sm font-bold text-white">
                    Certificados de trilha
                  </p>
                </div>
                <p class="text-xs text-white/30 mt-1">
                  Certificados emitidos ao completar trilhas de aprendizado
                </p>
              </div>
              <div class="p-6">
                <div class="flex flex-col gap-2">
                  <NuxtLink
                    v-for="cert in certificates"
                    :key="cert.code"
                    :to="`/certificados/${cert.code}`"
                    class="flex items-center gap-4 p-4 rounded-lg border border-white/[0.06] bg-white/[0.02] hover:bg-white/[0.04] transition-colors"
                  >
                    <div class="w-10 h-10 rounded-lg bg-white/[0.04] border border-white/[0.08] flex items-center justify-center shrink-0">
                      <UIcon
                        name="i-lucide-book-check"
                        class="w-5 h-5 text-white/30"
                      />
                    </div>
                    <div class="flex-1 min-w-0">
                      <p class="text-sm font-bold text-white">
                        {{ cert.learning_path?.title || 'Trilha' }}
                      </p>
                      <p class="text-xs text-white/30 font-mono mt-1">
                        {{ cert.code }}
                      </p>
                    </div>
                    <span class="text-xs text-white/30 tabular-nums shrink-0">{{ formatDate(cert.issued_at) }}</span>
                  </NuxtLink>
                </div>
              </div>
            </div>
          </template>

          <!-- ==================== PERSONALIZAR ==================== -->
          <template v-if="activeSection === 'customize'">
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Banner do perfil
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Escolha o banner exibido no topo do seu perfil publico
                </p>
              </div>
              <div class="p-6">
                <!-- Current banner preview -->
                <div class="relative w-full h-32 rounded-lg overflow-hidden mb-4 border border-white/[0.06]">
                  <img
                    :src="`/banners/${user?.profile_banner ?? 'cyber-map'}.webp`"
                    alt="Banner atual"
                    class="absolute inset-0 w-full h-full object-cover"
                  >
                  <div class="absolute inset-0 bg-gradient-to-t from-black/60 via-transparent to-transparent" />
                  <span class="absolute bottom-2 left-3 text-[10px] font-bold text-white/50 uppercase tracking-wider">
                    Banner atual
                  </span>
                </div>

                <!-- Banner options -->
                <div class="grid grid-cols-2 sm:grid-cols-3 gap-3">
                  <button
                    v-for="opt in bannerOptions"
                    :key="opt.value"
                    :disabled="bannerSaving"
                    class="relative rounded-lg overflow-hidden border-2 transition-all group"
                    :class="[
                      (user?.profile_banner ?? 'cyber-map') === opt.value
                        ? 'border-emerald-500/60 ring-1 ring-emerald-500/20'
                        : 'border-white/[0.08] hover:border-white/20',
                      bannerSaving ? 'opacity-50 cursor-wait' : 'cursor-pointer'
                    ]"
                    @click="setBanner(opt.value)"
                  >
                    <div class="aspect-[3/1] relative">
                      <img
                        :src="opt.src"
                        :alt="opt.label"
                        class="absolute inset-0 w-full h-full object-cover"
                      >
                    </div>
                    <div class="px-2 py-1.5 bg-black/40 flex items-center justify-between">
                      <span class="text-[10px] font-bold text-white/60">{{ opt.label }}</span>
                      <UIcon
                        v-if="(user?.profile_banner ?? 'cyber-map') === opt.value"
                        name="i-lucide-check"
                        class="w-3.5 h-3.5 text-emerald-400"
                      />
                    </div>
                  </button>
                </div>

                <p class="text-[10px] text-white/20 mt-4">
                  Mais banners em breve
                </p>
              </div>
            </div>
          </template>

          <!-- ==================== REDES SOCIAIS ==================== -->
          <template v-if="activeSection === 'social'">
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Redes sociais
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Links exibidos no seu perfil público
                </p>
              </div>
              <div class="p-6">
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
                  <div class="flex items-center gap-0">
                    <div class="flex items-center gap-1.5 px-2.5 py-1.5 rounded-l-md bg-white/[0.04] border border-r-0 border-white/[0.08] text-[11px] text-white/30 font-mono shrink-0">
                      <UIcon
                        name="i-simple-icons-youtube"
                        class="w-3.5 h-3.5"
                      />
                      youtube.com/@
                    </div>
                    <UInput
                      v-model="socialForm.youtube"
                      placeholder="canal"
                      size="sm"
                      class="flex-1"
                      :ui="{ base: 'rounded-l-none' }"
                    />
                  </div>
                  <div class="flex items-center gap-0">
                    <div class="flex items-center gap-1.5 px-2.5 py-1.5 rounded-l-md bg-white/[0.04] border border-r-0 border-white/[0.08] text-[11px] text-white/30 font-mono shrink-0">
                      <UIcon
                        name="i-simple-icons-reddit"
                        class="w-3.5 h-3.5"
                      />
                      reddit.com/u/
                    </div>
                    <UInput
                      v-model="socialForm.reddit"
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
            </div>
          </template>

          <!-- ==================== ASSINATURA ==================== -->
          <template v-if="activeSection === 'subscription'">
            <!-- Loading -->
            <div
              v-if="subscriptionLoading"
              class="flex items-center justify-center py-12"
            >
              <UIcon
                name="i-lucide-loader-2"
                class="w-5 h-5 animate-spin text-white/20"
              />
            </div>

            <template v-else>
              <!-- Header -->
              <div>
                <h2 class="text-lg font-bold text-white">
                  Assinatura
                </h2>
                <p class="text-sm text-white/30 mt-1">
                  Premium e Max oferecem acesso ilimitado a labs, trilhas e máquinas mais rápidas
                </p>
              </div>

              <!-- Plano atual -->
              <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
                <div class="px-6 py-4 border-b border-white/[0.06]">
                  <p class="text-sm font-bold text-white">
                    Plano atual
                  </p>
                </div>
                <div class="p-6 space-y-4">
                  <!-- Plan badge row -->
                  <div class="flex items-center gap-3 p-4 rounded-lg bg-white/[0.03] border border-white/[0.06]">
                    <span
                      class="w-5 h-5 rounded-full flex items-center justify-center shrink-0"
                      :class="currentTier === 'free'
                        ? 'bg-white/10'
                        : 'bg-emerald-500'"
                    >
                      <UIcon
                        :name="currentTier === 'free' ? 'i-lucide-minus' : 'i-lucide-check'"
                        class="w-3 h-3"
                        :class="currentTier === 'free' ? 'text-white/30' : 'text-black'"
                      />
                    </span>
                    <span class="text-sm font-bold text-white">
                      {{ tierLabel(currentTier) }}
                    </span>
                    <span
                      v-if="subscription?.entitlement?.expires_at"
                      class="text-xs text-white/30 px-2.5 py-1 rounded-full bg-white/[0.04] border border-white/[0.06]"
                    >
                      {{ daysUntilExpiry() }} dias para renovação
                    </span>
                    <span
                      v-else-if="subscription?.entitlement && !subscription.entitlement.expires_at"
                      class="text-xs text-white/30 px-2.5 py-1 rounded-full bg-white/[0.04] border border-white/[0.06]"
                    >
                      Vitalício
                    </span>
                    <span
                      v-if="subscription?.entitlement?.source"
                      class="text-xs text-white/30 px-2.5 py-1 rounded-full bg-white/[0.04] border border-white/[0.06]"
                    >
                      via {{ subscription.entitlement.source }}
                    </span>
                  </div>

                  <!-- Upgrade CTA -->
                  <NuxtLink
                    v-if="currentTier !== 'complete'"
                    to="/planos"
                    class="flex items-center justify-between p-4 rounded-lg border border-emerald-500/20 bg-emerald-500/[0.05] hover:bg-emerald-500/[0.08] transition-colors group"
                  >
                    <div class="flex items-center gap-3">
                      <span class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded bg-emerald-500 text-black">
                        Upgrade
                      </span>
                      <span class="text-sm text-white/60 group-hover:text-white/80 transition-colors">
                        {{ currentTier === 'free' ? 'Desbloqueie acesso completo com Premium ou Max' : 'Mude para Max e tenha acesso completo' }}
                      </span>
                    </div>
                    <span class="text-xs font-bold text-emerald-400 group-hover:text-emerald-300 transition-colors whitespace-nowrap">
                      Ver planos
                    </span>
                  </NuxtLink>

                  <!-- Manage plan -->
                  <div
                    v-if="subscription?.entitlement"
                    class="flex items-center gap-3"
                  >
                    <button
                      disabled
                      class="text-xs font-bold text-white/40 px-4 py-2 rounded-lg bg-white/[0.04] border border-white/[0.08] cursor-not-allowed"
                    >
                      Gerenciar plano
                    </button>
                  </div>
                </div>
              </div>

              <!-- Histórico de cobrança -->
              <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
                <div class="px-6 py-4 border-b border-white/[0.06]">
                  <p class="text-sm font-bold text-white">
                    Histórico de cobrança
                  </p>
                </div>
                <div class="p-6">
                  <p class="text-xs text-white/30">
                    Nenhuma cobrança registrada.
                  </p>
                </div>
              </div>

              <!-- Vouchers -->
              <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
                <div class="px-6 py-4 border-b border-white/[0.06]">
                  <div class="flex items-center justify-between">
                    <div>
                      <p class="text-sm font-bold text-white">
                        Vouchers
                      </p>
                      <p class="text-xs text-white/30 mt-1">
                        Resgate vouchers para estender seu acesso ou compartilhe com outros
                      </p>
                    </div>
                    <button
                      class="flex items-center gap-1.5 text-xs font-bold px-3 py-1.5 rounded-lg border border-emerald-500/30 text-emerald-400 hover:bg-emerald-500/10 transition-colors"
                      @click="showVoucherForm = !showVoucherForm"
                    >
                      <UIcon
                        name="i-lucide-plus"
                        class="w-3.5 h-3.5"
                      />
                      Resgatar voucher
                    </button>
                  </div>
                </div>
                <div class="p-6">
                  <form
                    v-if="showVoucherForm"
                    class="flex gap-2 max-w-sm mb-4"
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
                  <div
                    v-if="!showVoucherForm || (!voucherMsg && !voucherError)"
                    class="p-8 rounded-lg bg-white/[0.02] border border-dashed border-white/[0.06] flex items-center justify-center"
                  >
                    <p class="text-xs text-white/25">
                      Nenhum voucher disponível no momento.
                    </p>
                  </div>
                </div>
              </div>
            </template>
          </template>

          <!-- ==================== SEGURANCA ==================== -->
          <template v-if="activeSection === 'security'">
            <!-- Mudar email -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Mudar email
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Altere o email associado a sua conta
                </p>
              </div>
              <div class="p-6">
                <div
                  v-if="!editingEmail"
                  class="flex items-center justify-between"
                >
                  <p class="text-sm text-white/50 privacy-sensitive">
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
            </div>

            <!-- Mudar senha -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Mudar senha
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Enviaremos um link de redefinição para seu email
                </p>
              </div>
              <div class="p-6">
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
            </div>
          </template>

          <!-- ==================== PREFERENCIAS ==================== -->
          <template v-if="activeSection === 'preferences'">
            <!-- Aparência -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Aparência
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Personalize a interface da plataforma
                </p>
              </div>
              <div class="p-6">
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
            </div>

            <!-- Notificações -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Notificações
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Configure quais notificações deseja receber
                </p>
              </div>
              <div class="p-6">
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
            </div>

            <!-- Perfil público -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Perfil público
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Controle o que aparece no seu perfil público
                </p>
              </div>
              <div class="p-6">
                <div class="flex items-center justify-between p-3 border border-white/[0.08] rounded-lg">
                  <div>
                    <p class="text-sm text-white/60">
                      Exibir badges de certificação
                    </p>
                    <p class="text-xs text-white/25">
                      Mostra as badges das certificações que você conquistou, como a ECWP, no seu perfil público.
                    </p>
                  </div>
                  <button
                    class="relative w-9 h-5 rounded-full transition-colors shrink-0"
                    :class="user?.show_cert_badges ? 'bg-white/30' : 'bg-white/10'"
                    @click="togglePref('show_cert_badges', !user?.show_cert_badges)"
                  >
                    <span
                      class="absolute top-0.5 w-4 h-4 rounded-full bg-white transition-transform"
                      :class="user?.show_cert_badges ? 'left-[18px]' : 'left-0.5'"
                    />
                  </button>
                </div>
              </div>
            </div>

            <!-- Idioma -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Idioma
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Muda o idioma da interface
                </p>
              </div>
              <div class="p-6">
                <div class="flex items-center justify-between p-3 border border-white/[0.08] rounded-lg">
                  <div>
                    <p class="text-sm text-white/60">
                      Idioma da plataforma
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
          </template>

          <!-- ==================== VPN ==================== -->
          <template v-if="activeSection === 'vpn'">
            <!-- Configuração VPN -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <div class="flex items-center justify-between">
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
              </div>
              <div class="p-6">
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
                      <p class="text-sm font-mono font-bold text-white privacy-sensitive">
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
            </div>

            <!-- Instruções de instalação (only when configured) -->
            <div
              v-if="vpnConfig && !vpnLoading"
              class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden"
            >
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Instruções de instalação
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Passo a passo para conectar ao laboratório
                </p>
              </div>
              <div class="p-6">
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
            </div>

            <!-- Clientes VPN -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Clientes VPN
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Use o Bullet VPN para configuração automática, ou importe o .conf no WireGuard nativo
                </p>
              </div>
              <div class="p-6">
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
                      <p class="text-sm font-bold text-white">
                        Bullet VPN
                      </p>
                    </div>
                    <p class="text-xs text-white/30">
                      App desktop com importação automática do perfil
                    </p>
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
                      <p class="text-sm font-bold text-white">
                        WireGuard
                      </p>
                    </div>
                    <p class="text-xs text-white/30">
                      Client oficial para Windows, macOS e Linux
                    </p>
                  </a>
                </div>
              </div>
            </div>

            <!-- Região da máquina virtual -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Região da máquina virtual
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Selecione a região mais próxima para menor latência
                </p>
              </div>
              <div class="p-6">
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
            </div>

            <!-- Persistência -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Persistência
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Salve seu progresso e retome de onde parou, aplica-se à próxima sessão
                </p>
              </div>
              <div class="p-6">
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
          </template>

          <!-- ==================== TIMES CTF ==================== -->
          <template v-if="activeSection === 'ctf'">
            <!-- Seus times -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Seus times
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Crie ou entre em times para competir em CTFs juntos
                </p>
              </div>
              <div class="p-6">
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
            </div>

            <!-- Convites -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Convites
                </p>
              </div>
              <div class="p-6">
                <p class="text-xs text-white/30">
                  Nenhum convite pendente.
                </p>
              </div>
            </div>
          </template>

          <!-- ==================== DESENVOLVER ROOMS ==================== -->
          <template v-if="activeSection === 'rooms'">
            <!-- Suas rooms -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Suas rooms
                </p>
                <p class="text-xs text-white/30 mt-1">
                  Crie rooms com desafios, máquinas e perguntas para a comunidade
                </p>
              </div>
              <div class="p-6">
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
            </div>

            <!-- Como funciona -->
            <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] overflow-hidden">
              <div class="px-6 py-4 border-b border-white/[0.06]">
                <p class="text-sm font-bold text-white">
                  Como funciona
                </p>
              </div>
              <div class="p-6">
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
          </template>
        </div>
      </div>
    </div>
  </div>
</template>
