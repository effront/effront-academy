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
  <div class="ef-browser">
    <div class="ef-browser__bar">
      <button
        type="button"
        class="ef-browser__nav"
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
        class="ef-browser__nav"
        :disabled="!canForward"
        aria-label="Avançar"
        @click="go(1)"
      >
        <UIcon
          name="i-lucide-arrow-right"
          class="w-4 h-4"
        />
      </button>
      <button
        type="button"
        class="ef-browser__nav"
        aria-label="Recarregar"
        @click="reload"
      >
        <UIcon
          name="i-lucide-rotate-cw"
          class="w-4 h-4"
        />
      </button>

      <form
        class="ef-browser__addr"
        @submit.prevent="submitAddress"
      >
        <UIcon
          name="i-lucide-lock"
          class="ef-browser__lock w-3.5 h-3.5"
        />
        <input
          v-model="address"
          type="text"
          class="ef-browser__input"
          spellcheck="false"
          autocomplete="off"
          autocapitalize="off"
          aria-label="Barra de endereço"
        >
      </form>
    </div>

    <div class="ef-browser__view">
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
.ef-browser {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
}

.ef-browser__bar {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 7px 8px;
  background: #2b2f36;
  border-bottom: 1px solid #14161b;
}

.ef-browser__nav {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 26px;
  height: 26px;
  flex: none;
  color: #cfd4db;
  background: transparent;
  border: none;
  border-radius: 50%;
  cursor: pointer;
}

.ef-browser__nav:hover:not(:disabled) {
  background: #3a3f48;
  color: #fff;
}

.ef-browser__nav:disabled {
  opacity: 0.35;
  cursor: default;
}

.ef-browser__addr {
  display: flex;
  align-items: center;
  gap: 7px;
  flex: 1;
  min-width: 0;
  height: 28px;
  padding: 0 12px;
  background: #15171c;
  border: 1px solid #3a3f48;
  border-radius: 999px;
}

.ef-browser__lock {
  flex: none;
  color: #5fcf97;
}

.ef-browser__input {
  flex: 1;
  min-width: 0;
  color: #e4e8ee;
  background: transparent;
  border: none;
  outline: none;
  font-size: 12px;
}

.ef-browser__view {
  flex: 1;
  min-height: 0;
  background: #fff;
}
</style>
