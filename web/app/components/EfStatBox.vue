<script setup lang="ts">
// Caixa de metrica/spec: rotulo (eyebrow mono) + valor + dica opcional.
// Aposenta os blocos `border rounded-lg p-3` com radial-gradient inline
// repetidos em labs/[id], certificacoes/[slug], ewpt e ranking.
defineProps<{
  label: string
  hint?: string
  icon?: string
}>()
</script>

<template>
  <div class="rounded-lg border border-ef-primary bg-ef-container p-3">
    <div class="flex items-center gap-1.5 mb-1">
      <UIcon
        v-if="icon"
        :name="icon"
        class="w-3 h-3 text-ef-hint"
      />
      <EfFieldLabel>{{ label }}</EfFieldLabel>
    </div>
    <div class="text-sm text-ef-secondary">
      <slot />
    </div>
    <p
      v-if="hint"
      class="text-[11px] text-ef-hint mt-1"
    >
      {{ hint }}
    </p>
  </div>
</template>
