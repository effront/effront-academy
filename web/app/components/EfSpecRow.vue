<script setup lang="ts">
// Linha chave-valor: icone + rotulo a esquerda, valor a direita (tabular-nums).
// Consolida os cards "Detalhes"/metadados de lab, challenge e certificacao.
defineProps<{
  label: string
  icon?: string
}>()
</script>

<template>
  <div class="flex items-center justify-between gap-4 py-2.5">
    <div class="flex items-center gap-2 min-w-0">
      <UIcon
        v-if="icon"
        :name="icon"
        class="w-3.5 h-3.5 text-ef-hint shrink-0"
      />
      <span class="text-sm text-ef-subdued truncate">{{ label }}</span>
    </div>
    <span class="text-sm text-ef-primary tabular-nums text-right shrink-0">
      <slot />
    </span>
  </div>
</template>
