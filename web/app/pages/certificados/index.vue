<script setup lang="ts">
import { useHead, useAsyncData } from '#app'
import { useAuth } from '~/composables/useAuth'
import { useApi } from '~/composables/useApi'

definePageMeta({ auth: false })

useHead({ title: 'Certificados - Effront Academy' })

const { user } = useAuth()
const { $api } = useApi()

const verifyCode = ref('')
const router = useRouter()

function onSubmit() {
  const code = verifyCode.value.trim()
  if (!code) return
  router.push(`/certificados/${code}`)
}

interface MyCert {
  code: string
  issued_at: string
  pdf_url: string | null
  path_title: string
  path_slug: string
  certification_abbreviation: string | null
}

// So busca os certificados do usuario quando logado (precisa do cookie de sessao).
const { data: myCerts } = useAsyncData<MyCert[]>(
  'my-certificates',
  () => (user.value ? $api<MyCert[]>('/v1/certificates').catch(() => []) : Promise.resolve([])),
  { default: () => [], server: false, watch: [user] }
)

function formatDate(value: string) {
  return new Date(value).toLocaleDateString('pt-BR')
}
</script>

<template>
  <div class="min-h-screen px-4 sm:px-6 py-16">
    <div
      v-if="user"
      class="w-full max-w-3xl mx-auto"
    >
      <!-- Meus certificados -->
      <section class="mb-14">
        <h1 class="text-2xl font-bold tracking-tight text-white mb-1">
          Meus certificados
        </h1>
        <p class="text-sm text-white/40 mb-6">
          Certificados emitidos pela Effront Academy vinculados a sua conta
        </p>

        <div
          v-if="myCerts && myCerts.length"
          class="space-y-3"
        >
          <NuxtLink
            v-for="cert in myCerts"
            :key="cert.code"
            :to="`/certificados/${cert.code}`"
            class="flex items-center gap-4 p-4 rounded-xl bg-white/[0.02] border border-white/[0.08] hover:border-white/20 transition-colors group"
          >
            <div class="w-16 h-11 rounded-md overflow-hidden border border-white/[0.08] shrink-0">
              <img
                :src="cert.certification_abbreviation ? '/images/cert-ecwp-template.webp' : '/images/cert-template-dark.webp'"
                alt=""
                class="w-full h-full object-cover"
              >
            </div>
            <div class="flex-1 min-w-0">
              <div class="flex items-center gap-2">
                <p class="text-sm font-semibold text-white truncate">
                  {{ cert.path_title || 'Certificado' }}
                </p>
                <span
                  v-if="cert.certification_abbreviation"
                  class="shrink-0 text-[10px] font-bold tracking-wide px-1.5 py-0.5 rounded bg-amber-500/15 text-amber-400 border border-amber-500/20"
                >
                  {{ cert.certification_abbreviation }}
                </span>
              </div>
              <div class="flex items-center gap-3 mt-1">
                <span class="text-xs text-white/40 tabular-nums">{{ formatDate(cert.issued_at) }}</span>
                <span class="text-xs text-white/25 font-mono">{{ cert.code }}</span>
              </div>
            </div>
            <UIcon
              name="i-lucide-arrow-right"
              class="w-4 h-4 text-white/20 group-hover:text-white/50 transition-colors shrink-0"
            />
          </NuxtLink>
        </div>

        <div
          v-else
          class="text-center py-10 rounded-xl bg-white/[0.02] border border-white/[0.08]"
        >
          <UIcon
            name="i-lucide-award"
            class="w-8 h-8 text-white/20 mx-auto mb-3"
          />
          <p class="text-sm text-white/40">
            Voce ainda nao tem certificados. Conclua uma trilha para ganhar o seu primeiro.
          </p>
          <NuxtLink
            to="/trilhas"
            class="inline-block mt-4 text-xs text-emerald-400 hover:text-emerald-300 transition-colors"
          >
            Ver trilhas
          </NuxtLink>
        </div>
      </section>

      <!-- Verificar certificado (tambem disponivel para quem esta logado) -->
      <section class="max-w-md">
        <h2 class="text-base font-semibold text-white mb-1">
          Verificar um certificado
        </h2>
        <p class="text-sm text-white/40 mb-4">
          Valide a autenticidade de qualquer certificado pelo codigo de verificacao
        </p>
        <form
          class="flex flex-col sm:flex-row gap-3"
          @submit.prevent="onSubmit"
        >
          <UInput
            v-model="verifyCode"
            placeholder="Ex: ECWP-2026-A1B2 ou EFA-XXXXX"
            size="lg"
            class="flex-1"
          />
          <UButton
            type="submit"
            label="Verificar"
            color="neutral"
            variant="solid"
            size="lg"
            :disabled="!verifyCode.trim()"
          />
        </form>
      </section>
    </div>

    <!-- Nao logado: somente verificacao publica -->
    <div
      v-else
      class="w-full max-w-md mx-auto text-center flex flex-col items-center justify-center min-h-[60vh]"
    >
      <div class="mb-10">
        <div class="w-14 h-14 rounded-xl bg-white/[0.04] border border-white/[0.08] flex items-center justify-center mx-auto mb-5">
          <UIcon
            name="i-lucide-shield-check"
            class="w-7 h-7 text-white/40"
          />
        </div>
        <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
          Verificar Certificado
        </h1>
        <p class="text-sm text-white/40">
          Insira o codigo de verificacao para validar a autenticidade de um certificado emitido pela Effront Academy
        </p>
      </div>

      <form
        class="space-y-4 w-full"
        @submit.prevent="onSubmit"
      >
        <UInput
          v-model="verifyCode"
          placeholder="Ex: ECWP-2026-A1B2 ou EFA-XXXXX"
          size="lg"
          class="w-full"
          autofocus
        />
        <UButton
          type="submit"
          label="Verificar"
          color="neutral"
          variant="solid"
          size="lg"
          block
          :disabled="!verifyCode.trim()"
        />
      </form>

      <p class="text-xs text-white/20 mt-8">
        O codigo de verificacao pode ser encontrado no certificado digital ou no PDF emitido pela plataforma
      </p>
    </div>
  </div>
</template>
