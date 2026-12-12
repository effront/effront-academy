<script setup lang="ts">
const { privacyMode, togglePrivacy } = usePrivacy()

const tooltip = computed(() =>
  privacyMode.value ? 'Desativar modo privacidade' : 'Modo privacidade'
)
</script>

<template>
  <button
    :title="tooltip"
    :aria-label="tooltip"
    :aria-pressed="privacyMode"
    class="relative flex items-center justify-center w-8 h-8 rounded-lg transition-all duration-150"
    :class="privacyMode
      ? 'text-white/70 bg-white/[0.08] hover:bg-white/[0.12]'
      : 'text-white/25 hover:text-white/50 hover:bg-white/[0.04]'"
    @click="togglePrivacy"
  >
    <UIcon
      :name="privacyMode ? 'i-lucide-eye-off' : 'i-lucide-eye'"
      class="w-4 h-4"
    />
    <span
      v-if="privacyMode"
      class="absolute top-1 right-1 w-1.5 h-1.5 rounded-full bg-white/60"
    />
  </button>
</template>
