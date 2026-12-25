<script setup lang="ts">
// Clippy - assistente de dicas no canto inferior esquerdo do desktop do lab.
// Portado do portfolio do autor (clippy.gif + balao estilo Office), substitui a
// janela de "Dicas": clicar no Clippy abre o balao e navega pelas dicas da aula
// (front_matter.hints). Texto sempre escapado, nunca HTML.
import { computed, ref } from 'vue'

const props = defineProps<{ hints: string[] }>()

const open = ref(false)
const index = ref(0)

function toggle(): void {
  if (open.value) {
    open.value = false
    return
  }
  index.value = 0
  open.value = true
}

function next(): void {
  if (!props.hints.length) return
  index.value = (index.value + 1) % props.hints.length
}

function close(): void {
  open.value = false
}

const current = computed(() => props.hints[index.value] ?? '')
</script>

<template>
  <div class="ef-clippy">
    <button
      type="button"
      class="clippy-bounce"
      aria-label="Clippy - dicas"
      @click="toggle"
    >
      <img
        src="/clippy.gif"
        alt="Clippy"
        width="76"
        height="92"
        draggable="false"
      >
    </button>

    <div
      v-if="open"
      class="clippy-bubble"
      @click.stop
    >
      <template v-if="props.hints.length">
        <span class="clippy-bubble__num">Dica {{ index + 1 }}/{{ props.hints.length }}</span>
        <p class="clippy-bubble__text">
          {{ current }}
        </p>
        <button
          v-if="props.hints.length > 1"
          type="button"
          class="clippy-bubble__next"
          @click="next"
        >
          Próxima dica
        </button>
      </template>
      <p
        v-else
        class="clippy-bubble__text"
      >
        Não tenho dicas pra essa aula 🤷
      </p>
      <button
        type="button"
        class="clippy-bubble-close"
        aria-label="Fechar"
        @click="close"
      >
        ×
      </button>
      <span class="clippy-bubble-tail" />
    </div>
  </div>
</template>

<style scoped>
.ef-clippy {
  display: flex;
  align-items: flex-end;
  gap: 8px;
}

/* Clippy pulando (portado do portfolio) */
.clippy-bounce {
  flex-shrink: 0;
  padding: 0;
  background: none;
  border: none;
  cursor: pointer;
  animation: clippy-bounce 1.4s ease-in-out infinite;
  transform-origin: bottom center;
}

.clippy-bounce img {
  display: block;
  filter: drop-shadow(0 4px 8px rgba(0, 0, 0, 0.4));
}

@keyframes clippy-bounce {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-8px); }
}

/* Balao estilo Office (portado do portfolio), com a cauda apontando para a
   esquerda, em direcao ao Clippy. */
.clippy-bubble {
  position: relative;
  margin-bottom: 16px;
  background: #fffde7;
  border: 1.5px solid #d4a017;
  border-radius: 12px;
  padding: 12px 30px 12px 14px;
  font-family: "Segoe UI", Tahoma, Verdana, sans-serif;
  font-size: 12.5px;
  line-height: 1.55;
  color: #1a1a1a;
  max-width: 240px;
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.25);
  animation: clippy-in 0.18s cubic-bezier(0.34, 1.56, 0.64, 1);
}

@keyframes clippy-in {
  from { opacity: 0; transform: scale(0.8) translateY(10px); }
  to { opacity: 1; transform: scale(1) translateY(0); }
}

.clippy-bubble__num {
  display: block;
  margin-bottom: 4px;
  font-size: 10px;
  font-weight: 700;
  letter-spacing: 0.1em;
  text-transform: uppercase;
  color: #b8860b;
}

.clippy-bubble__text {
  margin: 0;
}

.clippy-bubble__next {
  margin-top: 8px;
  padding: 3px 10px;
  font-size: 11px;
  font-weight: 700;
  color: #5a4300;
  background: #ffe9a8;
  border: 1px solid #d4a017;
  border-radius: 6px;
  cursor: pointer;
}

.clippy-bubble__next:hover {
  background: #ffdf85;
}

.clippy-bubble-close {
  position: absolute;
  top: 6px;
  right: 8px;
  background: none;
  border: none;
  font-size: 15px;
  line-height: 1;
  color: #888;
  cursor: pointer;
  padding: 0;
}

.clippy-bubble-close:hover {
  color: #333;
}

.clippy-bubble-tail {
  position: absolute;
  left: -10px;
  bottom: 18px;
  width: 0;
  height: 0;
  border-top: 8px solid transparent;
  border-bottom: 8px solid transparent;
  border-right: 10px solid #d4a017;
}

.clippy-bubble-tail::after {
  content: "";
  position: absolute;
  left: 2px;
  top: -7px;
  width: 0;
  height: 0;
  border-top: 7px solid transparent;
  border-bottom: 7px solid transparent;
  border-right: 9px solid #fffde7;
}

@media (prefers-reduced-motion: reduce) {
  .clippy-bounce { animation: none; }
}
</style>
