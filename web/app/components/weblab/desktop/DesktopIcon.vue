<script setup lang="ts">
// Icone do desktop: abre o app com duplo-clique (mouse) e com Enter/Espaco
// (teclado). E um botao real, focavel e com aria-label.
defineProps<{
  icon: string
  iconImg?: string
  label: string
}>()

const emit = defineEmits<{ open: [] }>()
</script>

<template>
  <button
    type="button"
    class="ef-icon"
    :aria-label="`Abrir ${label}`"
    @click="emit('open')"
    @keydown.enter.prevent="emit('open')"
    @keydown.space.prevent="emit('open')"
  >
    <span
      class="ef-icon__glyph"
      :class="{ 'ef-icon__glyph--img': iconImg }"
    >
      <img
        v-if="iconImg"
        :src="iconImg"
        :alt="label"
        class="ef-icon__img"
        draggable="false"
      >
      <UIcon
        v-else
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
  gap: 5px;
  width: 78px;
  padding: 6px 4px;
  background: transparent;
  border: 1px solid transparent;
  cursor: pointer;
  color: #f4f8f8;
}

.ef-icon:hover,
.ef-icon:focus-visible {
  background: rgba(255, 255, 255, 0.14);
  border-color: rgba(255, 255, 255, 0.4);
  border-style: dotted;
  outline: none;
}

.ef-icon__glyph {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 44px;
  height: 44px;
  color: #1f4fd0;
  background: #d7dce1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
}

/* Com imagem, sem o chanfro cinza: o icone-app aparece limpo. */
.ef-icon__glyph--img {
  background: transparent;
  border: none;
}

.ef-icon__img {
  width: 42px;
  height: 42px;
  object-fit: contain;
  filter: drop-shadow(0 2px 3px rgba(0, 0, 0, 0.55));
}

.ef-icon__label {
  font-size: 11px;
  font-weight: 600;
  line-height: 1.2;
  text-align: center;
  text-shadow: 0 1px 2px rgba(0, 0, 0, 0.7);
  word-break: break-word;
}
</style>
