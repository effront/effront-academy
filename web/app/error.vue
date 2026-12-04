<script setup lang="ts">
const props = defineProps<{
  error: {
    statusCode: number
    message: string
  }
}>()

const title = computed(() => {
  if (props.error.statusCode === 404) return 'Página não encontrada'
  if (props.error.statusCode === 403) return 'Acesso negado'
  return 'Algo deu errado'
})

const description = computed(() => {
  if (props.error.statusCode === 404) return 'O conteúdo que você procura não existe ou foi movido.'
  if (props.error.statusCode === 403) return 'Você não tem permissão para acessar este recurso.'
  return 'Ocorreu um erro inesperado. Tente novamente.'
})

function handleError() {
  clearError({ redirect: '/' })
}
</script>

<template>
  <div class="min-h-screen bg-black flex items-center justify-center px-6">
    <div class="text-center max-w-md">
      <p class="text-6xl font-extrabold tracking-tight text-white/10 mb-4">
        {{ error.statusCode }}
      </p>
      <h1 class="text-xl font-bold tracking-tight text-white mb-2">
        {{ title }}
      </h1>
      <p class="text-sm text-neutral-500 mb-8">
        {{ description }}
      </p>
      <button
        class="px-4 py-2 text-sm font-bold text-white border border-[#1a1a1a] rounded-md hover:border-white/20 transition-colors"
        @click="handleError"
      >
        Voltar ao início
      </button>
    </div>
  </div>
</template>
