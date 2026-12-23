<script setup lang="ts">
// Icone do desktop: abre o app com duplo-clique (mouse) e com Enter/Espaco
// (teclado). E um botao real, focavel e com aria-label.
defineProps<{
  icon: string
  label: string
}>()

const emit = defineEmits<{ open: [] }>()
</script>

<template>
  <button
    type="button"
    class="ef-icon"
    :aria-label="`Abrir ${label}`"
    @dblclick="emit('open')"
    @keydown.enter.prevent="emit('open')"
    @keydown.space.prevent="emit('open')"
  >
    <span class="ef-icon__glyph">
      <UIcon
        :name="icon"
        class="w-7 h-7"
      />
    </span>
    <span class="ef-icon__label">{{ label }}</span>
  </button>
</template>

<style scoped>
.ef-icon {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  width: 76px;
  padding: 6px 4px;
  background: transparent;
  border: 1px solid transparent;
  cursor: pointer;
  color: #e9fff4;
}

.ef-icon:hover,
.ef-icon:focus-visible {
  background: rgba(15, 107, 69, 0.3);
  border-color: rgba(120, 220, 170, 0.5);
  outline: none;
}

.ef-icon__glyph {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 40px;
  height: 40px;
  color: #8be6b6;
  background: #0d1f17;
  border: 2px solid;
  border-color: #3b5b4d #0a130f #0a130f #3b5b4d;
}

.ef-icon__label {
  font-family: "Courier New", monospace;
  font-size: 11px;
  line-height: 1.2;
  text-align: center;
  text-shadow: 0 1px 2px rgba(0, 0, 0, 0.8);
  word-break: break-word;
}
</style>
