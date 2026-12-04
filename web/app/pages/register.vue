<script setup lang="ts">
definePageMeta({ middleware: 'guest' })

const { register } = useAuth()
const toast = useToast()

const form = reactive({
  name: '',
  email: '',
  password: '',
  passwordConfirmation: ''
})
const loading = ref(false)
const success = ref(false)

async function onSubmit() {
  loading.value = true
  try {
    const data = await register(form.name, form.email, form.password, form.passwordConfirmation)
    success.value = true
    toast.add({ title: data.message || 'Conta criada! Verifique seu email.', color: 'success' })
  } catch (e: unknown) {
    const err = e as Record<string, Record<string, Record<string, string | string[]>>>
    const details = err?.data?.error?.details as string[] | undefined
    const msg = details?.join(', ') || (err?.data?.error?.message as string) || 'Erro ao criar conta'
    toast.add({ title: msg, color: 'error' })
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
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_center,_rgba(255,255,255,0.03)_0%,transparent_70%)]" />
      <div class="relative w-72 opacity-40">
        <img
          src="/illustrations/penetration.svg"
          alt=""
          class="w-full"
        >
      </div>
      <div class="absolute bottom-8 left-8 right-8">
        <div class="flex items-center gap-4 mb-4">
          <div class="flex items-center gap-2">
            <img
              src="/icons/terminal.svg"
              alt=""
              class="w-4 h-4 invert opacity-20"
            >
            <span class="text-[10px] text-white/20 uppercase tracking-wider">Labs práticos</span>
          </div>
          <div class="flex items-center gap-2">
            <img
              src="/icons/shield-check.svg"
              alt=""
              class="w-4 h-4 invert opacity-20"
            >
            <span class="text-[10px] text-white/20 uppercase tracking-wider">Certificados</span>
          </div>
          <div class="flex items-center gap-2">
            <img
              src="/icons/gauge.svg"
              alt=""
              class="w-4 h-4 invert opacity-20"
            >
            <span class="text-[10px] text-white/20 uppercase tracking-wider">XP e ranking</span>
          </div>
        </div>
        <p class="text-xs text-white/15">
          62 aulas, 10 módulos, 5 trilhas
        </p>
      </div>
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
              Enviamos um email de confirmação. Verifique sua caixa de entrada.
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
            Comece grátis e tenha acesso a todas as aulas livres
          </p>

          <form
            class="flex flex-col gap-4"
            @submit.prevent="onSubmit"
          >
            <div>
              <label class="block text-xs font-bold text-white/50 mb-2">Nome</label>
              <input
                v-model="form.name"
                placeholder="Seu nome"
                required
                autofocus
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <div>
              <label class="block text-xs font-bold text-white/50 mb-2">Email</label>
              <input
                v-model="form.email"
                type="email"
                placeholder="você@email.com"
                required
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <div>
              <label class="block text-xs font-bold text-white/50 mb-2">Senha</label>
              <input
                v-model="form.password"
                type="password"
                placeholder="Mínimo 6 caracteres"
                required
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <div>
              <label class="block text-xs font-bold text-white/50 mb-2">Confirmar senha</label>
              <input
                v-model="form.passwordConfirmation"
                type="password"
                placeholder="Repita a senha"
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
                Criando...
              </span>
              <span v-else>Criar conta grátis</span>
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
