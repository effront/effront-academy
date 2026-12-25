<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRoute } from 'vue-router'
import { useApi } from '~/composables/useApi'

const { $api } = useApi()
const route = useRoute()

type Status = 'loading' | 'success' | 'error'
const status = ref<Status>('loading')
const errorMsg = ref('')

onMounted(() => {
  const raw = route.query.confirmation_token
  const token = typeof raw === 'string' ? raw : ''
  if (!token) {
    status.value = 'error'
    errorMsg.value = 'Link de confirmação inválido - o token está ausente.'
    return
  }
  $api('/v1/users/confirmation', { method: 'GET', query: { confirmation_token: token } })
    .then(() => {
      status.value = 'success'
    })
    .catch(() => {
      status.value = 'error'
      errorMsg.value = 'Não foi possível confirmar o e-mail, o link pode ter expirado ou já ter sido usado.'
    })
})
</script>

<template>
  <div class="min-h-[80vh] flex items-center justify-center px-6">
    <div class="w-full max-w-sm text-center">
      <div
        v-if="status === 'loading'"
        class="p-6 bg-white/[0.03] border border-white/[0.08] rounded-md"
      >
        <UIcon
          name="i-lucide-loader-circle"
          class="size-8 text-neutral-400 animate-spin mx-auto mb-4"
        />
        <p class="text-sm text-neutral-300">
          Confirmando seu e-mail...
        </p>
      </div>

      <div
        v-else-if="status === 'success'"
        class="p-6 bg-white/[0.03] border border-white/[0.08] rounded-md"
      >
        <UIcon
          name="i-lucide-circle-check"
          class="size-10 text-emerald-400 mx-auto mb-4"
        />
        <h1 class="text-xl font-bold tracking-tight text-white mb-1">
          E-mail confirmado
        </h1>
        <p class="text-sm text-neutral-400 mb-6">
          Sua conta na Effront Academy está ativa, faça login para começar.
        </p>
        <UButton
          to="/login"
          label="Entrar"
          color="neutral"
          variant="solid"
          size="lg"
          block
        />
      </div>

      <div
        v-else
        class="p-6 bg-white/[0.03] border border-white/[0.08] rounded-md"
      >
        <UIcon
          name="i-lucide-circle-alert"
          class="size-10 text-red-400 mx-auto mb-4"
        />
        <h1 class="text-xl font-bold tracking-tight text-white mb-1">
          Confirmação falhou
        </h1>
        <p class="text-sm text-neutral-400 mb-6">
          {{ errorMsg }}
        </p>
        <UButton
          to="/login"
          label="Ir para login"
          color="neutral"
          variant="solid"
          size="lg"
          block
        />
        <p class="mt-4 text-xs text-neutral-500">
          Se precisar, peça um novo link de confirmação ao entrar.
        </p>
      </div>
    </div>
  </div>
</template>
