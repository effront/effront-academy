<script setup lang="ts">
definePageMeta({ middleware: 'guest' })

const { $api } = useApi()
const toast = useToast()

const email = ref('')
const loading = ref(false)
const sent = ref(false)
const emailInput = ref()

onMounted(() => {
  const el = emailInput.value?.$el?.querySelector('input')
  el?.focus()
})

async function onSubmit() {
  loading.value = true
  try {
    await $api('/v1/users/password', {
      method: 'POST',
      body: { user: { email: email.value } }
    })
  } catch {
    // Always show success to prevent email enumeration
  } finally {
    loading.value = false
    sent.value = true
    toast.add({ title: 'Verifique seu email', color: 'success' })
  }
}
</script>

<template>
  <div class="min-h-[80vh] flex items-center justify-center px-6">
    <div class="w-full max-w-sm">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-1">
        Recuperar senha
      </h1>
      <p class="text-sm text-neutral-500 mb-8">
        Enviaremos instruções para redefinir sua senha
      </p>

      <div
        v-if="sent"
        class="p-6 bg-white/[0.03] border border-white/[0.08] rounded-md text-center"
      >
        <p class="text-sm text-neutral-300 mb-4">
          Se o email existir, enviaremos instruções para redefinir sua senha.
        </p>
        <NuxtLink
          to="/login"
          class="text-sm text-white hover:underline"
        >
          Voltar para login
        </NuxtLink>
      </div>

      <form
        v-else
        class="flex flex-col gap-4"
        @submit.prevent="onSubmit"
      >
        <UFormField label="Email">
          <UInput
            ref="emailInput"
            v-model="email"
            type="email"
            placeholder="você@email.com"
            required
            size="lg"
          />
        </UFormField>

        <UButton
          type="submit"
          label="Enviar"
          color="neutral"
          variant="solid"
          size="lg"
          block
          :loading="loading"
        />
      </form>

      <p
        v-if="!sent"
        class="mt-6 text-sm text-center text-neutral-500"
      >
        Lembrou a senha?
        <NuxtLink
          to="/login"
          class="text-white hover:underline"
        >
          Entrar
        </NuxtLink>
      </p>
    </div>
  </div>
</template>
