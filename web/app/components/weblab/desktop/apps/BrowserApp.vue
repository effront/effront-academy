<script setup lang="ts">
// Navegador do desktop: desenha a moldura classica de um browser (voltar,
// avancar, recarregar e barra de endereco) por cima do VirtualBrowser, que
// continua sendo o unico dono do iframe sandbox e de toda a seguranca. A barra
// de endereco apenas emite 'navigate' - o motor do WebLab nao muda.
import { computed, ref, watch } from 'vue'
import type { VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  response: VirtualResponse | null
  hostname: string
  path: string
}>()

const emit = defineEmits<{
  navigate: [payload: { method: string, path: string, body?: Record<string, string> }]
}>()

const fullUrl = computed(() => `https://${props.hostname}${props.path}`)

// Pilha de navegacao local, so para voltar/avancar (o motor nao guarda isso).
const stack = ref<string[]>([])
const pos = ref(-1)
let internal = false

watch(() => props.path, (p) => {
  if (p == null) return
  if (internal) {
    internal = false
    return
  }
  stack.value = [...stack.value.slice(0, pos.value + 1), p]
  pos.value = stack.value.length - 1
}, { immediate: true })

const canBack = computed(() => pos.value > 0)
const canForward = computed(() => pos.value < stack.value.length - 1)

function go(delta: number): void {
  const next = pos.value + delta
  const target = stack.value[next]
  if (target === undefined) return
  pos.value = next
  internal = true
  emit('navigate', { method: 'GET', path: target })
}

function reload(): void {
  emit('navigate', { method: 'GET', path: props.path })
}

// Barra de endereco: mostra a URL completa, aceita tanto URL completa quanto so
// o caminho e navega no Enter.
const address = ref('')
watch(fullUrl, (url) => {
  address.value = url
}, { immediate: true })

function submitAddress(): void {
  const raw = address.value.trim()
  if (!raw) return
  let path = raw
  const marker = props.hostname
  const at = marker ? raw.indexOf(marker) : -1
  if (at !== -1) path = raw.slice(at + marker.length)
  if (!path.startsWith('/')) path = `/${path}`
  emit('navigate', { method: 'GET', path })
}
</script>

<template>
  <div class="ef-fx">
    <!-- Faixa de abas estilo Firefox classico (Aero) -->
    <div class="ef-fx__tabs">
      <span class="ef-fx__appbtn">Firefox <span class="ef-fx__caret">▾</span></span>
      <span class="ef-fx__tab">
        <img
          src="/weblab/icons/firefox.svg"
          alt=""
          class="ef-fx__fav"
          draggable="false"
        >
        <span class="ef-fx__tabtitle">{{ props.hostname }}</span>
        <span class="ef-fx__tabx">✕</span>
      </span>
      <span class="ef-fx__newtab">+</span>
    </div>

    <!-- Barra de ferramentas -->
    <div class="ef-fx__toolbar">
      <div class="ef-fx__navgroup">
        <button
          type="button"
          class="ef-fx__round ef-fx__back"
          :disabled="!canBack"
          aria-label="Voltar"
          @click="go(-1)"
        >
          <UIcon
            name="i-lucide-arrow-left"
            class="w-4 h-4"
          />
        </button>
        <button
          type="button"
          class="ef-fx__round ef-fx__fwd"
          :disabled="!canForward"
          aria-label="Avançar"
          @click="go(1)"
        >
          <UIcon
            name="i-lucide-arrow-right"
            class="w-4 h-4"
          />
        </button>
      </div>

      <form
        class="ef-fx__urlbar"
        @submit.prevent="submitAddress"
      >
        <img
          src="/weblab/icons/firefox.svg"
          alt=""
          class="ef-fx__site"
          draggable="false"
        >
        <input
          v-model="address"
          type="text"
          class="ef-fx__input"
          spellcheck="false"
          autocomplete="off"
          autocapitalize="off"
          aria-label="Barra de endereço"
        >
        <span
          class="ef-fx__star"
          aria-hidden="true"
        >☆</span>
        <button
          type="button"
          class="ef-fx__reload"
          aria-label="Recarregar"
          @click="reload"
        >
          <UIcon
            name="i-lucide-rotate-cw"
            class="w-3.5 h-3.5"
          />
        </button>
      </form>

      <div class="ef-fx__search">
        <span
          class="ef-fx__g"
          aria-hidden="true"
        >G</span>
        <input
          type="text"
          class="ef-fx__input ef-fx__searchinput"
          placeholder="Pesquisar"
          aria-label="Busca (decorativa)"
          disabled
        >
        <UIcon
          name="i-lucide-search"
          class="ef-fx__searchicon w-3.5 h-3.5"
        />
      </div>

      <button
        type="button"
        class="ef-fx__round ef-fx__home"
        aria-label="Pagina inicial"
        @click="submitAddress"
      >
        <UIcon
          name="i-lucide-home"
          class="w-4 h-4"
        />
      </button>
    </div>

    <div class="ef-fx__view">
      <VirtualBrowser
        :response="props.response"
        :hostname="props.hostname"
        :path="props.path"
        hide-address
        fill
        @navigate="emit('navigate', $event)"
      />
    </div>
  </div>
</template>

<style scoped>
.ef-fx {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
  font-family: "Segoe UI", Tahoma, sans-serif;
}

/* --- Faixa de abas --- */
.ef-fx__tabs {
  display: flex;
  align-items: flex-end;
  gap: 4px;
  padding: 5px 6px 0;
  background: linear-gradient(#c3cedd, #aab8cc);
  border-bottom: 1px solid #8a98ad;
}

.ef-fx__appbtn {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 12px 5px;
  margin-bottom: 2px;
  font-size: 12px;
  font-weight: 600;
  color: #fff;
  background: linear-gradient(#f08a3c, #d9601a);
  border: 1px solid #b24e10;
  border-radius: 4px 4px 0 0;
  text-shadow: 0 1px 1px rgba(0, 0, 0, 0.3);
  user-select: none;
}

.ef-fx__caret {
  font-size: 9px;
  opacity: 0.9;
}

.ef-fx__tab {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  max-width: 220px;
  padding: 6px 10px 7px;
  font-size: 12px;
  color: #2a2f36;
  background: linear-gradient(#fdfdfd, #eef2f6);
  border: 1px solid #8a98ad;
  border-bottom: none;
  border-radius: 6px 6px 0 0;
  user-select: none;
}

.ef-fx__fav {
  width: 15px;
  height: 15px;
  flex: none;
}

.ef-fx__tabtitle {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.ef-fx__tabx {
  font-size: 10px;
  color: #8a909a;
  flex: none;
}

.ef-fx__newtab {
  padding: 2px 8px 4px;
  margin-bottom: 3px;
  font-size: 15px;
  font-weight: 600;
  color: #5a6472;
  user-select: none;
}

/* --- Barra de ferramentas --- */
.ef-fx__toolbar {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 7px 9px;
  background: linear-gradient(#f4f7fb, #dbe4ef);
  border-bottom: 1px solid #a9b6c8;
}

.ef-fx__navgroup {
  display: inline-flex;
  gap: 4px;
  flex: none;
}

.ef-fx__round {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 28px;
  flex: none;
  color: #4a5568;
  background: linear-gradient(#fdfefe, #d4dce7);
  border: 1px solid #9aa8bc;
  border-radius: 50%;
  cursor: pointer;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.7);
}

.ef-fx__round:hover:not(:disabled) {
  background: linear-gradient(#ffffff, #c6d2e2);
}

.ef-fx__round:active:not(:disabled) {
  background: linear-gradient(#c6d2e2, #dbe4ef);
}

.ef-fx__round:disabled {
  opacity: 0.4;
  cursor: default;
}

.ef-fx__urlbar {
  display: flex;
  align-items: center;
  gap: 7px;
  flex: 1;
  min-width: 0;
  height: 28px;
  padding: 0 8px 0 7px;
  background: #fff;
  border: 1px solid #8fa0b6;
  border-radius: 4px;
  box-shadow: inset 0 1px 2px rgba(0, 0, 0, 0.12);
}

.ef-fx__site {
  width: 16px;
  height: 16px;
  flex: none;
}

.ef-fx__input {
  flex: 1;
  min-width: 0;
  color: #1c2530;
  background: transparent;
  border: none;
  outline: none;
  font-size: 12px;
}

.ef-fx__star {
  flex: none;
  font-size: 14px;
  color: #c9a21a;
}

.ef-fx__reload {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 20px;
  height: 20px;
  flex: none;
  color: #5a6472;
  background: transparent;
  border: none;
  border-left: 1px solid #d6dde6;
  padding-left: 4px;
  cursor: pointer;
}

.ef-fx__reload:hover {
  color: #1c2530;
}

.ef-fx__search {
  display: flex;
  align-items: center;
  gap: 6px;
  width: 170px;
  flex: none;
  height: 28px;
  padding: 0 8px;
  background: #fff;
  border: 1px solid #8fa0b6;
  border-radius: 4px;
  box-shadow: inset 0 1px 2px rgba(0, 0, 0, 0.12);
}

.ef-fx__g {
  flex: none;
  font-weight: 700;
  color: #4285f4;
  font-size: 13px;
}

.ef-fx__searchinput {
  font-style: italic;
  color: #8a909a;
}

.ef-fx__searchicon {
  flex: none;
  color: #8a909a;
}

.ef-fx__view {
  flex: 1;
  min-height: 0;
  background: #fff;
}

@media (max-width: 620px) {
  .ef-fx__search {
    display: none;
  }
}
</style>
