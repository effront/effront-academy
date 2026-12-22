<script setup lang="ts">
definePageMeta({ auth: false })

useHead({ title: 'Verificar Certificado - Effront Academy' })

const verifyCode = ref('')
const router = useRouter()

function onSubmit() {
  const code = verifyCode.value.trim()
  if (!code) return
  router.push(`/certificados/${code}`)
}
</script>

<template>
  <div class="min-h-screen flex items-center justify-center px-4 sm:px-6 py-16">
    <div class="w-full max-w-md text-center">
      <!-- Logo / branding -->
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

      <!-- Verification form -->
      <form
        class="space-y-4"
        @submit.prevent="onSubmit"
      >
        <UInput
          v-model="verifyCode"
          placeholder="Ex: EWPT-2026-A1B2 ou CERT-XXXXX"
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

      <!-- Help text -->
      <p class="text-xs text-white/20 mt-8">
        O codigo de verificacao pode ser encontrado no certificado digital ou no PDF emitido pela plataforma
      </p>
    </div>
  </div>
</template>
