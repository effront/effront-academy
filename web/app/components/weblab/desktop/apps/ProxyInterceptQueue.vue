<script setup lang="ts">
// Sub-aba Intercept do Borp: mostra a requisicao do navegador retida (a mais
// antiga da fila), editavel, com Encaminhar e Descartar. Encaminhar envia de
// fato pelo motor (via forward do runner) e atualiza a view do navegador;
// Descartar joga fora. O liga/desliga do intercept fica na barra do topo.
import { computed, ref, watch } from 'vue'
import { draftFromRequest, draftToRequest } from '~/lib/weblab/proxyKit'
import type { DraftRequest } from '~/lib/weblab/proxyKit'
import type { PendingIntercept } from '~/composables/useProxyTools'
import type { VirtualRequest } from '~/lib/weblab/types'

const props = defineProps<{
  enabled: boolean
  pending: PendingIntercept[]
  forward: (id: string, editedReq?: VirtualRequest) => void
  drop: (id: string) => void
}>()

const methods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE']
const draft = ref<DraftRequest>({ method: 'GET', path: '/', bodyText: '' })

// Trata uma requisicao por vez (a primeira da fila), como num proxy real.
const current = computed<PendingIntercept | null>(() => props.pending[0] ?? null)
const queuedBehind = computed(() => Math.max(0, props.pending.length - 1))

watch(current, (item) => {
  if (item) draft.value = draftFromRequest(item.req)
}, { immediate: true })

function onForward(): void {
  const item = current.value
  if (!item) return
  props.forward(item.id, draftToRequest(draft.value))
}

function onDrop(): void {
  const item = current.value
  if (item) props.drop(item.id)
}
</script>

<template>
  <div class="ef-intercept">
    <div
      v-if="!enabled"
      class="ef-intercept__notice"
    >
      <UIcon
        name="i-lucide-play"
        class="w-5 h-5 text-ef-subdued"
      />
      <p class="ef-intercept__notice-title">
        Interceptação desligada
      </p>
      <p class="ef-intercept__notice-text">
        Ligue a interceptação na barra do topo para segurar e editar as
        requisições do navegador antes de enviá-las ao servidor.
      </p>
    </div>

    <div
      v-else-if="!current"
      class="ef-intercept__notice"
    >
      <UIcon
        name="i-lucide-pause"
        class="w-5 h-5 text-ef-subdued"
      />
      <p class="ef-intercept__notice-title">
        Aguardando navegação
      </p>
      <p class="ef-intercept__notice-text">
        Clique num link ou envie um formulário no navegador. A requisição vai
        parar aqui para você editar.
      </p>
    </div>

    <div
      v-else
      class="ef-intercept__editor"
    >
      <p
        v-if="queuedBehind > 0"
        class="ef-intercept__queued"
      >
        {{ queuedBehind }} requisição(ões) na fila atrás desta.
      </p>

      <div class="ef-intercept__line">
        <select
          v-model="draft.method"
          class="ef-intercept__method"
        >
          <option
            v-for="method in methods"
            :key="method"
            :value="method"
          >
            {{ method }}
          </option>
        </select>
        <input
          v-model="draft.path"
          type="text"
          spellcheck="false"
          class="ef-intercept__path"
        >
      </div>

      <label class="ef-intercept__field">
        <span class="ef-intercept__label">Corpo (uma linha chave=valor)</span>
        <textarea
          v-model="draft.bodyText"
          rows="3"
          spellcheck="false"
          class="ef-intercept__body"
        />
      </label>

      <div class="ef-intercept__buttons">
        <button
          type="button"
          class="ef-intercept__forward"
          @click="onForward"
        >
          <UIcon
            name="i-lucide-send"
            class="w-3.5 h-3.5"
          />
          Encaminhar
        </button>
        <button
          type="button"
          class="ef-intercept__drop"
          @click="onDrop"
        >
          <UIcon
            name="i-lucide-trash-2"
            class="w-3.5 h-3.5"
          />
          Descartar
        </button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.ef-intercept {
  display: flex;
  flex-direction: column;
  gap: 10px;
  font-size: 12px;
  color: #d4dbe3;
}

.ef-intercept__notice {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  padding: 28px 16px;
  text-align: center;
}

.ef-intercept__notice-title {
  font-size: 13px;
  font-weight: 700;
  color: #e6ebf1;
}

.ef-intercept__notice-text {
  max-width: 24rem;
  font-size: 12px;
  line-height: 1.5;
  color: #8a94a1;
}

.ef-intercept__editor {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.ef-intercept__queued {
  font-size: 11px;
  color: #f3d79a;
}

.ef-intercept__line {
  display: flex;
  gap: 8px;
}

.ef-intercept__method,
.ef-intercept__path,
.ef-intercept__body {
  font-family: "Courier New", monospace;
  font-size: 12px;
  color: #e6ebf1;
  background: #11161c;
  border: 1px solid #3a414b;
  border-radius: 4px;
}

.ef-intercept__method {
  padding: 6px 8px;
}

.ef-intercept__path {
  flex: 1;
  padding: 6px 9px;
}

.ef-intercept__path:focus,
.ef-intercept__body:focus,
.ef-intercept__method:focus {
  outline: none;
  border-color: #1f4fd0;
}

.ef-intercept__field {
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.ef-intercept__label {
  font-size: 11px;
  color: #9aa4b1;
}

.ef-intercept__body {
  width: 100%;
  padding: 8px;
  resize: vertical;
}

.ef-intercept__buttons {
  display: flex;
  gap: 8px;
}

.ef-intercept__forward,
.ef-intercept__drop {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 6px 12px;
  font-size: 12px;
  font-weight: 700;
  border-radius: 4px;
  cursor: pointer;
  border: 1px solid transparent;
}

.ef-intercept__forward {
  color: #052b18;
  background: #22c55e;
}

.ef-intercept__forward:hover {
  background: #34d873;
}

.ef-intercept__drop {
  color: #e9b4b0;
  background: #2b313a;
  border-color: #3a414b;
}

.ef-intercept__drop:hover {
  color: #ffd4d4;
}
</style>
