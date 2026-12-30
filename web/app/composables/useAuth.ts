import { clearNuxtData, useNuxtApp } from '#app'

interface User {
  id: string
  email: string
  name: string
  username: string | null
  bio: string | null
  role: 'student' | 'editor' | 'admin' | 'moderator' | 'support'
  confirmed: boolean
  created_at: string
  avatar_url: string | null
  theme: string
  locale: string
  notify_progress: boolean
  notify_new_content: boolean
  vm_region: string
  vm_persistence: boolean
  current_streak: number
  longest_streak: number
  last_activity_date: string | null
  tier: 'free' | 'essential' | 'complete'
  hat_color: 'white' | 'black' | 'grey' | 'red'
  profile_banner: string
  show_cert_badges: boolean
  streak_status: 'active' | 'frozen' | 'pending' | 'inactive'
  streak_freezes_available: number
  github_url: string | null
  linkedin_url: string | null
  twitter_url: string | null
  youtube_url: string | null
  reddit_url: string | null
  website_url: string | null
}

export function useAuth() {
  const user = useState<User | null>('auth:user', () => null)
  const loading = useState('auth:loading', () => false)
  const { $api } = useApi()
  const nuxtApp = useNuxtApp()

  // Limpa o cache de dados do Nuxt (useAsyncData/useFetch) ao trocar de sessao.
  // Sem isso, as stats por usuario (dashboard, ranking, matriculas, certificados)
  // ficam com o valor da conta anterior ate um hard refresh, porque o getCachedData
  // reaproveita o payload. runWithContext porque isso roda depois de um await, quando
  // o contexto do Nuxt ja nao esta ativo.
  function clearUserDataCache() {
    void nuxtApp.runWithContext(() => {
      clearNuxtData()
    })
  }

  async function fetchUser() {
    try {
      loading.value = true
      const data = await $api<{ user: User }>('/v1/me')
      user.value = data.user
    } catch {
      user.value = null
    } finally {
      loading.value = false
    }
  }

  async function login(email: string, password: string) {
    const data = await $api<{ user: User }>('/v1/users/sign_in', {
      method: 'POST',
      body: { user: { email, password } }
    })
    user.value = data.user
    clearUserDataCache()
    return data.user
  }

  async function register(name: string, email: string, password: string, passwordConfirmation: string, inviteCode?: string) {
    const data = await $api<{ user: User, message: string }>('/v1/users', {
      method: 'POST',
      body: { user: { name, email, password, password_confirmation: passwordConfirmation, invite_code: inviteCode } }
    })
    return data
  }

  async function logout() {
    await $api('/v1/users/sign_out', { method: 'DELETE' })
    user.value = null
    clearUserDataCache()
    await navigateTo('/login')
  }

  async function updateMe(payload: Record<string, unknown>) {
    const data = await $api<{ user: User }>('/v1/me', {
      method: 'PATCH',
      body: payload
    })
    if (data.user) user.value = data.user
    return data
  }

  async function sendPasswordReset() {
    return await $api<{ message: string }>('/v1/me/send_password_reset', {
      method: 'POST'
    })
  }

  async function updateEmail(email: string) {
    const data = await $api<{ user: User, message: string }>('/v1/me/update_email', {
      method: 'PATCH',
      body: { email }
    })
    if (data.user) user.value = data.user
    return data
  }

  async function uploadAvatar(file: File) {
    const form = new FormData()
    form.append('file', file)
    const data = await $api<{ user: User }>('/v1/avatar', {
      method: 'POST',
      body: form
    })
    if (data.user) user.value = data.user
    return data
  }

  async function removeAvatar() {
    const data = await $api<{ user: User }>('/v1/avatar', {
      method: 'DELETE'
    })
    if (data.user) user.value = data.user
    return data
  }

  const isLoggedIn = computed(() => !!user.value)
  const isAdmin = computed(() => user.value?.role === 'admin')

  return { user, loading, fetchUser, login, register, logout, updateMe, sendPasswordReset, updateEmail, uploadAvatar, removeAvatar, isLoggedIn, isAdmin }
}
