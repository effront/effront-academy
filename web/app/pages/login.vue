<script setup lang="ts">
definePageMeta({ middleware: 'guest' })

const { login, fetchUser } = useAuth()
const route = useRoute()
const toast = useToast()

const form = reactive({ email: '', password: '' })
const loading = ref(false)
const error = ref('')
const emailInput = ref<HTMLInputElement>()

onMounted(() => emailInput.value?.focus())

async function onSubmit() {
  error.value = ''
  loading.value = true
  try {
    await login(form.email, form.password)
    await fetchUser()
    const redirect = (route.query.redirect as string) || '/dashboard'
    await navigateTo(redirect, { replace: true })
  } catch (e: unknown) {
    const err = e as { status?: number, statusCode?: number, data?: { error?: { message?: string } } }
    const status = err?.status || err?.statusCode || 0
    if (status >= 500 || status === 0) {
      error.value = 'Servidor indisponível, tente novamente em instantes'
    } else if (err?.data?.error?.message) {
      error.value = err.data.error.message
    } else {
      error.value = 'Email ou senha incorretos'
    }
    toast.add({ title: error.value, color: 'error' })
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="min-h-[calc(100vh-3.5rem)] flex">
    <!-- Left: banner background -->
    <div
      class="hidden lg:flex lg:w-1/2 relative items-end justify-start border-r border-white/[0.06] overflow-hidden"
    >
      <img
        src="/images/auth-banner.webp"
        alt=""
        class="absolute inset-0 w-full h-full object-cover scale-x-[-1]"
        draggable="false"
      >
      <div class="absolute inset-0 bg-gradient-to-r from-black/80 via-black/50 to-black/30" />
      <div class="absolute inset-0 bg-gradient-to-t from-black/70 via-transparent to-black/20" />
    </div>

    <!-- Right: form -->
    <div class="flex-1 flex items-center justify-center px-6">
      <div class="w-full max-w-sm">
        <div class="flex items-center gap-2 mb-10">
          <img
            src="/logos/effront-mark.png"
            alt="Effront"
            class="w-7 h-7"
          >
          <span class="text-sm font-bold text-white/50">Academy</span>
        </div>

        <h1
          class="text-3xl font-extrabold tracking-tight text-white mb-1"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Bem-vindo de volta
        </h1>
        <p class="text-sm text-white/40 mb-8">
          Acesse sua conta para continuar aprendendo
        </p>

        <form
          class="flex flex-col gap-5"
          @submit.prevent="onSubmit"
        >
          <div>
            <label
              for="login-email"
              class="block text-xs font-bold text-white/50 mb-2"
            >Email</label>
            <input
              id="login-email"
              ref="emailInput"
              v-model="form.email"
              type="email"
              placeholder="você@email.com"
              required
              autocomplete="email"
              class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
            >
          </div>

          <div>
            <div class="flex items-center justify-between mb-2">
              <label
                for="login-password"
                class="text-xs font-bold text-white/50"
              >Senha</label>
              <NuxtLink
                to="/forgot-password"
                class="text-[10px] text-white/25 hover:text-white/50 transition-colors"
              >
                Esqueceu a senha?
              </NuxtLink>
            </div>
            <input
              id="login-password"
              v-model="form.password"
              type="password"
              placeholder="Sua senha"
              required
              autocomplete="current-password"
              class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
            >
          </div>

          <button
            type="submit"
            :disabled="loading"
            class="w-full py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.1)] disabled:opacity-50 disabled:cursor-not-allowed mt-2"
          >
            <span
              v-if="loading"
              class="flex items-center justify-center gap-2"
            >
              <UIcon
                name="i-lucide-loader-2"
                class="w-4 h-4 animate-spin"
              />
              Entrando...
            </span>
            <span v-else>Entrar</span>
          </button>
        </form>

        <p class="mt-8 text-sm text-center text-white/30">
          Não tem conta?
          <NuxtLink
            to="/register"
            class="text-white font-bold hover:underline"
          >
            Criar conta grátis
          </NuxtLink>
        </p>
      </div>
    </div>
  </div>
</template>
