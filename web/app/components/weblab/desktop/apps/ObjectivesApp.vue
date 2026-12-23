<script setup lang="ts">
// App do desktop que lista os objetivos do WebLab (hunt/fix/retest). So leitura
// dos dados declarativos do spec: titulo, descricao e uma dica derivada do
// assert (metodo + path esperados). Texto sempre escapado, nunca HTML.
import type { WebLabObjective } from '~/lib/weblab/types'

const props = defineProps<{ objectives: WebLabObjective[] }>()

function hint(obj: WebLabObjective): string {
  const method = obj.assert.method ?? 'GET'
  const path = obj.assert.path ?? ''
  if (!path) return ''
  return `${method} ${path}`
}

const items = computed(() => props.objectives ?? [])
</script>

<template>
  <div class="ef-objectives">
    <p
      v-if="!items.length"
      class="ef-objectives__empty"
    >
      Este laboratório não tem objetivos declarados.
    </p>
    <ol
      v-else
      class="ef-objectives__list"
    >
      <li
        v-for="obj in items"
        :key="obj.id"
        class="ef-objectives__item"
      >
        <p class="ef-objectives__title">
          {{ obj.title }}
        </p>
        <p
          v-if="obj.description"
          class="ef-objectives__desc"
        >
          {{ obj.description }}
        </p>
        <p
          v-if="hint(obj)"
          class="ef-objectives__hint"
        >
          Dica: {{ hint(obj) }}
        </p>
      </li>
    </ol>
  </div>
</template>

<style scoped>
.ef-objectives {
  font-family: "Courier New", monospace;
  color: #d4ece0;
}

.ef-objectives__empty {
  font-size: 12px;
  color: #7f8f88;
}

.ef-objectives__list {
  display: flex;
  flex-direction: column;
  gap: 10px;
  margin: 0;
  padding: 0;
  list-style: none;
}

.ef-objectives__item {
  padding: 8px 10px;
  background: #0d1f17;
  border-left: 3px solid #0f6b45;
}

.ef-objectives__title {
  font-size: 13px;
  font-weight: 700;
  color: #e9fff4;
}

.ef-objectives__desc {
  margin-top: 4px;
  font-size: 12px;
  line-height: 1.5;
  color: #b7ccc1;
}

.ef-objectives__hint {
  margin-top: 6px;
  font-size: 11px;
  color: #8be6b6;
}
</style>
