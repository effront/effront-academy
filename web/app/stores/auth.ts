import { defineStore } from 'pinia'

interface User {
  id: string
  email: string
  name: string
  role: 'student' | 'editor' | 'admin'
  confirmed: boolean
  created_at: string
}

export const useAuthStore = defineStore('auth', () => {
  const { $api } = useApi()

  const user = useState<User | null>('auth:user', () => null)
  const loading = ref(false)

  const isLoggedIn = computed(() => !!user.value)
  const isAdmin = computed(() => user.value?.role === 'admin')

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
    return data.user
  }

  async function register(name: string, email: string, password: string, passwordConfirmation: string) {
    const data = await $api<{ user: User; message: string }>('/v1/users', {
      method: 'POST',
      body: { user: { name, email, password, password_confirmation: passwordConfirmation } }
    })
    return data
  }

  async function logout() {
    await $api('/v1/users/sign_out', { method: 'DELETE' })
    user.value = null
    navigateTo('/login')
  }

  return { user, loading, isLoggedIn, isAdmin, fetchUser, login, register, logout }
})
