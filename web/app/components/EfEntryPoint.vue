<script setup lang="ts">
// Box de destaque do ponto de entrada (IP/URL do alvo): valor grande em mono,
// botao copiar. O valor vem via slot para suportar estados (ex: "visivel em Ns").
const props = withDefaults(defineProps<{
  label?: string
  copyValue?: string
}>(), { label: 'Entry Point' })

const copied = ref(false)

function copy() {
  const value = props.copyValue
  if (!value) return
  navigator.clipboard.writeText(value)
    .then(() => {
      copied.value = true
      setTimeout(() => {
        copied.value = false
      }, 1500)
    })
    .catch(() => { /* clipboard indisponivel: ignora silenciosamente */ })
}
</script>

<template>
  <div class="rounded-lg border border-ef-emphasis bg-ef-container-inset p-4">
    <EfFieldLabel class="mb-2">
      {{ label }}
    </EfFieldLabel>
    <div class="flex items-center gap-3">
      <div class="text-lg font-mono font-semibold text-ef-primary truncate">
        <slot />
      </div>
      <button
        v-if="copyValue"
        type="button"
        class="ml-auto p-1.5 rounded hover:bg-ef-container-hover transition-colors shrink-0"
        title="Copiar"
        @click="copy"
      >
        <UIcon
          :name="copied ? 'i-lucide-check' : 'i-lucide-clipboard'"
          class="w-4 h-4"
          :class="copied ? 'text-emerald-400' : 'text-ef-hint'"
        />
      </button>
    </div>
  </div>
</template>
