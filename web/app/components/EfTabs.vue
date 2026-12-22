<script setup lang="ts">
// Abas on-system (underline emerald). A pagina controla o conteudo por v-model;
// este componente so renderiza os cabecalhos e emite a aba ativa.
interface TabItem {
  key: string
  label: string
  icon?: string
}

defineProps<{
  items: TabItem[]
  modelValue: string
}>()

const emit = defineEmits<{ 'update:modelValue': [key: string] }>()

function select(key: string) {
  emit('update:modelValue', key)
}
</script>

<template>
  <div
    role="tablist"
    class="flex items-center gap-1 border-b border-ef-primary overflow-x-auto"
  >
    <button
      v-for="t in items"
      :key="t.key"
      type="button"
      role="tab"
      :aria-selected="t.key === modelValue"
      class="relative -mb-px px-4 py-2.5 text-sm font-medium border-b-2 transition-colors whitespace-nowrap"
      :class="t.key === modelValue
        ? 'text-ef-primary border-emerald-500'
        : 'text-ef-subdued border-transparent hover:text-ef-secondary'"
      @click="select(t.key)"
    >
      <span class="inline-flex items-center gap-2">
        <UIcon
          v-if="t.icon"
          :name="t.icon"
          class="w-4 h-4"
        />
        {{ t.label }}
      </span>
    </button>
  </div>
</template>
