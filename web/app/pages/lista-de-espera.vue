<script setup lang="ts">
import { useApi } from '~/composables/useApi'

definePageMeta({ middleware: 'guest' })

const { $api } = useApi()
const toast = useToast()

const form = reactive({
  email: '',
  source: '',
  experienceLevel: '',
  consent: false,
  // Honeypot: fica escondido, humano nunca preenche. Bot que preencher e ignorado.
  website: ''
})
const loading = ref(false)
const success = ref(false)
const error = ref('')
const emailInput = ref<HTMLInputElement>()

const sources = [
  { value: 'google', label: 'Google' },
  { value: 'youtube', label: 'YouTube' },
  { value: 'instagram', label: 'Instagram' },
  { value: 'tiktok', label: 'TikTok' },
  { value: 'linkedin', label: 'LinkedIn' },
  { value: 'amigo', label: 'Indicação de amigo' },
  { value: 'evento', label: 'Evento' },
  { value: 'outro', label: 'Outro' }
]
const levels = [
  { value: 'iniciante', label: 'Iniciante' },
  { value: 'intermediario', label: 'Intermediário' },
  { value: 'avancado', label: 'Avançado' }
]

onMounted(() => emailInput.value?.focus())

async function onSubmit() {
  error.value = ''
  if (!form.consent) {
    error.value = 'É preciso aceitar o aviso por e-mail para entrar na lista'
    return
  }
  loading.value = true
  try {
    const data = await $api<{ message: string }>('/v1/waitlist', {
      method: 'POST',
      body: {
        waitlist: {
          email: form.email,
          source: form.source || undefined,
          experience_level: form.experienceLevel || undefined,
          consent: form.consent,
          website: form.website
        }
      }
    })
    success.value = true
    toast.add({ title: data.message, color: 'success' })
  } catch (e: unknown) {
    const err = (e ?? {}) as { status?: number, statusCode?: number, data?: { error?: { message?: string } } }
    const status = err.status || err.statusCode || 0
    if (status === 429) {
      error.value = 'Muitas tentativas, tente de novo em instantes'
    } else if (status >= 500 || status === 0) {
      error.value = 'Servidor indisponível, tente novamente em instantes'
    } else {
      error.value = err.data?.error?.message || 'Não foi possível entrar na lista'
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
    <div class="flex-1 flex items-center justify-center px-6 py-12">
      <div class="w-full max-w-sm">
        <template v-if="success">
          <div class="text-center">
            <div class="w-16 h-16 rounded-2xl bg-green-500/10 border border-green-500/20 flex items-center justify-center mx-auto mb-6">
              <UIcon
                name="i-lucide-mail-check"
                class="w-8 h-8 text-green-400"
              />
            </div>
            <h1
              class="text-2xl font-extrabold tracking-tight text-white mb-2"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Você está na lista
            </h1>
            <p class="text-sm text-white/40 mb-8">
              A gente avisa por e-mail assim que abrir uma vaga, fique de olho na caixa de entrada.
            </p>
            <NuxtLink to="/">
              <button class="px-8 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90">
                Voltar ao início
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
            Entre na lista de espera
          </h1>
          <p class="text-sm text-white/40 mb-8">
            O cadastro é por convite. Deixe seu e-mail e a gente avisa assim que abrir vaga.
          </p>

          <form
            class="flex flex-col gap-4"
            @submit.prevent="onSubmit"
          >
            <div>
              <label
                for="wl-email"
                class="block text-xs font-bold text-white/50 mb-2"
              >Email</label>
              <input
                id="wl-email"
                ref="emailInput"
                v-model="form.email"
                type="email"
                placeholder="você@email.com"
                required
                autocomplete="email"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all"
              >
            </div>

            <!-- Honeypot: escondido de gente, visivel pra bot -->
            <div
              aria-hidden="true"
              class="absolute left-[-9999px] top-[-9999px] h-0 w-0 overflow-hidden"
            >
              <label for="wl-website">Website</label>
              <input
                id="wl-website"
                v-model="form.website"
                type="text"
                tabindex="-1"
                autocomplete="off"
              >
            </div>

            <div>
              <label
                for="wl-source"
                class="block text-xs font-bold text-white/50 mb-2"
              >Como você chegou até aqui? <span class="text-white/25 font-normal">(opcional)</span></label>
              <select
                id="wl-source"
                v-model="form.source"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all appearance-none"
              >
                <option
                  value=""
                  class="bg-neutral-900"
                >
                  Prefiro não dizer
                </option>
                <option
                  v-for="s in sources"
                  :key="s.value"
                  :value="s.value"
                  class="bg-neutral-900"
                >
                  {{ s.label }}
                </option>
              </select>
            </div>

            <div>
              <label
                for="wl-level"
                class="block text-xs font-bold text-white/50 mb-2"
              >Seu nível <span class="text-white/25 font-normal">(opcional)</span></label>
              <select
                id="wl-level"
                v-model="form.experienceLevel"
                class="w-full bg-white/[0.03] border border-white/[0.08] rounded-lg px-4 py-3 text-sm text-white focus:outline-none focus:border-white/[0.15] focus:bg-white/[0.05] transition-all appearance-none"
              >
                <option
                  value=""
                  class="bg-neutral-900"
                >
                  Prefiro não dizer
                </option>
                <option
                  v-for="l in levels"
                  :key="l.value"
                  :value="l.value"
                  class="bg-neutral-900"
                >
                  {{ l.label }}
                </option>
              </select>
            </div>

            <label class="flex items-start gap-3 cursor-pointer mt-1">
              <input
                v-model="form.consent"
                type="checkbox"
                class="mt-0.5 h-4 w-4 shrink-0 rounded border-white/20 bg-white/[0.03] accent-white"
              >
              <span class="text-xs text-white/40 leading-relaxed">
                Concordo em receber um e-mail quando abrir vaga. Usamos seu e-mail só para esse aviso, nada de spam, e você pode pedir a remoção quando quiser.
              </span>
            </label>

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
                Enviando...
              </span>
              <span v-else>Entrar na lista</span>
            </button>

            <p
              v-if="error"
              class="text-xs text-red-400 text-center"
            >
              {{ error }}
            </p>
          </form>

          <p class="mt-8 text-sm text-center text-white/30">
            Já tem convite?
            <NuxtLink
              to="/register"
              class="text-white font-bold hover:underline"
            >
              Criar conta
            </NuxtLink>
          </p>
        </template>
      </div>
    </div>
  </div>
</template>
