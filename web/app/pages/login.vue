<script setup lang="ts">
definePageMeta({ middleware: 'guest' })

const { login, fetchUser } = useAuth()
const route = useRoute()
const toast = useToast()

const form = reactive({ email: '', password: '' })
const loading = ref(false)
const error = ref('')

async function onSubmit() {
  error.value = ''
  loading.value = true
  try {
    await login(form.email, form.password)
    await fetchUser()
    const redirect = (route.query.redirect as string) || '/dashboard'
    await navigateTo(redirect, { replace: true })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string>>> & Record<string, unknown>
    if (err?.data?.error?.message) {
      error.value = err.data.error.message
    } else if (err?.status) {
      error.value = 'Email ou senha incorretos'
    } else {
      error.value = 'Servidor indisponível, tente novamente em instantes'
    }
    toast.add({ title: error.value, color: 'error' })
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="min-h-[calc(100vh-3.5rem)] flex">
    <!-- Left: illustration -->
    <div
      class="hidden lg:flex lg:w-1/2 relative items-center justify-center border-r border-white/[0.06]"
      style="background: linear-gradient(180deg, #030303 0%, #080808 100%);"
    >
      <div
        class="absolute inset-0"
        style="background: radial-gradient(ellipse at 50% 40%, rgba(255,255,255,0.04) 0%, transparent 60%), radial-gradient(circle 500px at 30% 80%, rgba(255,255,255,0.02) 0%, transparent 70%);"
      />
      <div class="relative w-80 opacity-40">
        <img
          src="/illustrations/servicehero.svg"
          alt=""
          class="w-full"
        >
      </div>
      <div class="absolute bottom-8 left-8 right-8">
        <p class="text-sm text-white/20 leading-relaxed">
          "Segurança não é um produto, é um processo."
        </p>
        <p class="text-xs text-white/10 mt-1">
          Bruce Schneier
        </p>
      </div>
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
            <label class="block text-xs font-bold text-white/50 mb-2">Email</label>
            <input
              v-model="form.email"
              type="email"
              placeholder="você@email.com"
              required
              autofocus
              class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
            >
          </div>

          <div>
            <div class="flex items-center justify-between mb-2">
              <label class="text-xs font-bold text-white/50">Senha</label>
              <NuxtLink
                to="/forgot-password"
                class="text-[10px] text-white/25 hover:text-white/50 transition-colors"
              >
                Esqueceu a senha?
              </NuxtLink>
            </div>
            <input
              v-model="form.password"
              type="password"
              placeholder="Sua senha"
              required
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
