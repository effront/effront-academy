<script setup lang="ts">
// App "Dicas" do desktop de lab real: dicas da aula (front_matter.hints) reveladas
// uma a uma, pra o aluno so abrir quando travar. Texto sempre escapado, nunca HTML.
import { ref } from 'vue'

const props = defineProps<{ items: string[] }>()

const revealed = ref<Set<number>>(new Set())

function reveal(index: number): void {
  const next = new Set(revealed.value)
  next.add(index)
  revealed.value = next
}
</script>

<template>
  <div class="ef-hints">
    <div class="ef-hints__head">
      <UIcon
        name="i-lucide-lightbulb"
        class="w-3.5 h-3.5 ef-hints__head-icon"
      />
      <span class="ef-hints__head-name">Dicas</span>
    </div>

    <div
      v-if="props.items.length"
      class="ef-hints__list"
    >
      <div
        v-for="(item, i) in props.items"
        :key="i"
        class="ef-hints__item"
      >
        <button
          v-if="!revealed.has(i)"
          type="button"
          class="ef-hints__reveal"
          @click="reveal(i)"
        >
          <UIcon
            name="i-lucide-eye"
            class="w-3.5 h-3.5"
          />
          Mostrar dica {{ i + 1 }}
        </button>
        <p
          v-else
          class="ef-hints__text"
        >
          <span class="ef-hints__num">Dica {{ i + 1 }}</span>
          {{ item }}
        </p>
      </div>
    </div>

    <p
      v-else
      class="ef-hints__empty"
    >
      Este laboratório não tem dicas.
    </p>
  </div>
</template>

<style scoped>
.ef-hints {
  display: flex;
  flex-direction: column;
  height: 100%;
  background: #0c0f12;
  color: #e9eef2;
  font-family: "Segoe UI", system-ui, sans-serif;
}

.ef-hints__head {
  display: flex;
  align-items: center;
  gap: 7px;
  padding: 10px 14px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.07);
  background: rgba(255, 255, 255, 0.02);
}

.ef-hints__head-icon {
  color: #fbbf24;
}

.ef-hints__head-name {
  font-size: 12px;
  font-weight: 700;
  color: rgba(255, 255, 255, 0.8);
}

.ef-hints__list {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 8px;
  padding: 12px;
  overflow-y: auto;
}

.ef-hints__reveal {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  padding: 9px 12px;
  width: 100%;
  border-radius: 8px;
  font-size: 12px;
  font-weight: 600;
  color: rgba(251, 191, 36, 0.85);
  background: rgba(251, 191, 36, 0.08);
  border: 1px dashed rgba(251, 191, 36, 0.3);
  cursor: pointer;
  transition: background 0.15s ease;
}

.ef-hints__reveal:hover {
  background: rgba(251, 191, 36, 0.14);
}

.ef-hints__text {
  padding: 11px 13px;
  border-radius: 8px;
  font-size: 13px;
  line-height: 1.5;
  color: rgba(255, 255, 255, 0.78);
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.06);
}

.ef-hints__num {
  display: block;
  margin-bottom: 4px;
  font-size: 10px;
  font-weight: 700;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: rgba(251, 191, 36, 0.7);
}

.ef-hints__empty {
  padding: 18px;
  font-size: 12px;
  color: rgba(255, 255, 255, 0.4);
}
</style>
