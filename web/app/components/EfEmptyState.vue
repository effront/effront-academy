<script setup lang="ts">
// Estado vazio honesto: icone + titulo + descricao + slot de acao (CTA).
// Usado quando ainda nao ha dado (ex: "seja o primeiro a adicionar um write-up"),
// nunca como "em breve" chapado.
defineProps<{
  icon: string
  title: string
  description?: string
}>()
</script>

<template>
  <div class="flex flex-col items-center text-center py-12 px-6 rounded-xl border border-dashed border-ef-primary bg-ef-container-inset">
    <UIcon
      :name="icon"
      class="w-8 h-8 text-ef-ghost mb-3"
    />
    <p class="text-sm font-medium text-ef-secondary">
      {{ title }}
    </p>
    <p
      v-if="description"
      class="text-xs text-ef-subdued mt-1 max-w-sm leading-relaxed"
    >
      {{ description }}
    </p>
    <div
      v-if="$slots.default"
      class="mt-4"
    >
      <slot />
    </div>
  </div>
</template>
