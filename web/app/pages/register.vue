<script setup lang="ts">
definePageMeta({ middleware: 'guest' })

const { register } = useAuth()
const toast = useToast()

const route = useRoute()

const form = reactive({
  inviteCode: (route.query.code as string) || '',
  name: '',
  email: '',
  password: '',
  passwordConfirmation: ''
})
const loading = ref(false)
const success = ref(false)
const error = ref('')
const inviteInput = ref<HTMLInputElement>()

onMounted(() => inviteInput.value?.focus())

async function onSubmit() {
  error.value = ''
  loading.value = true
  try {
    const data = await register(form.name, form.email, form.password, form.passwordConfirmation, form.inviteCode)
    success.value = true
    toast.add({ title: data.message || 'Conta criada! Verifique seu email.', color: 'success' })
  } catch (e: unknown) {
    const err = e as { status?: number, statusCode?: number, data?: { error?: { message?: string, details?: string[] } } }
    const status = err?.status || err?.statusCode || 0
    if (status >= 500 || status === 0) {
      error.value = 'Servidor indisponível, tente novamente em instantes'
    } else {
      const details = err?.data?.error?.details
      const msg = details?.join(', ') || err?.data?.error?.message || 'Erro ao criar conta'
      error.value = msg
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
        <template v-if="success">
          <div class="text-center">
            <div class="w-16 h-16 rounded-2xl bg-green-500/10 border border-green-500/20 flex items-center justify-center mx-auto mb-6">
              <UIcon
                name="i-lucide-check-circle"
                class="w-8 h-8 text-green-400"
              />
            </div>
            <h1
              class="text-2xl font-extrabold tracking-tight text-white mb-2"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Conta criada
            </h1>
            <p class="text-sm text-white/40 mb-8">
              Enviamos um email de confirmação, verifique sua caixa de entrada.
            </p>
            <NuxtLink to="/login">
              <button class="px-8 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90">
                Ir para login
              </button>
            </NuxtLink>
          </div>
        </template>

        <template v-else>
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
            Criar conta
          </h1>
          <p class="text-sm text-white/40 mb-8">
            Cadastro por convite, insira seu código para criar uma conta
          </p>

          <form
            class="flex flex-col gap-4"
            @submit.prevent="onSubmit"
          >
            <div>
              <label
                for="register-invite"
                class="block text-xs font-bold text-white/50 mb-2"
              >Código de convite</label>
              <input
                id="register-invite"
                ref="inviteInput"
                v-model="form.inviteCode"
                placeholder="Ex: a1b2c3d4"
                required
                autocomplete="off"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all font-mono tracking-widest"
              >
              <p class="mt-2 text-xs text-white/30">
                Não tem convite?
                <NuxtLink
                  to="/lista-de-espera"
                  class="text-white/60 font-semibold hover:text-white hover:underline"
                >
                  Entre na lista de espera
                </NuxtLink>
              </p>
            </div>

            <div>
              <label
                for="register-name"
                class="block text-xs font-bold text-white/50 mb-2"
              >Nome</label>
              <input
                id="register-name"
                v-model="form.name"
                placeholder="Seu nome"
                required
                autocomplete="name"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <div>
              <label
                for="register-email"
                class="block text-xs font-bold text-white/50 mb-2"
              >Email</label>
              <input
                id="register-email"
                v-model="form.email"
                type="email"
                placeholder="você@email.com"
                required
                autocomplete="email"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <div>
              <label
                for="register-password"
                class="block text-xs font-bold text-white/50 mb-2"
              >Senha</label>
              <input
                id="register-password"
                v-model="form.password"
                type="password"
                placeholder="Mínimo 6 caracteres"
                required
                autocomplete="new-password"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <div>
              <label
                for="register-password-confirm"
                class="block text-xs font-bold text-white/50 mb-2"
              >Confirmar senha</label>
              <input
                id="register-password-confirm"
                v-model="form.passwordConfirmation"
                type="password"
                placeholder="Repita a senha"
                required
                autocomplete="new-password"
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
                Criando...
              </span>
              <span v-else>Criar conta</span>
            </button>
          </form>

          <p class="mt-8 text-sm text-center text-white/30">
            Já tem conta?
            <NuxtLink
              to="/login"
              class="text-white font-bold hover:underline"
            >
              Entrar
            </NuxtLink>
          </p>
        </template>
      </div>
    </div>
  </div>
</template>
