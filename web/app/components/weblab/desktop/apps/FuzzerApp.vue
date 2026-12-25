<script setup lang="ts">
// Fuzzer de rotas do desktop, no estilo do ZatchBuster da Effront. A UX e a cara
// sao da ferramenta real, mas aqui NAO roda o binario Zig: dispara a wordlist
// contra o MESMO VirtualServer em memoria (funcao send), sem rede e sem criar um
// segundo motor. A logica pura (classificar/normalizar/wordlist) vem de
// lib/weblab/fuzzer (varrida pelo guard noExec).
import { computed, onBeforeUnmount, ref } from 'vue'
import { DEFAULT_WORDLIST, classifyStatus, fuzzPath, parseWordlist } from '~/lib/weblab/fuzzer'
import type { FuzzResult } from '~/lib/weblab/fuzzer'
import type { VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  send: (req: VirtualRequest) => VirtualResponse | null
  host: string
}>()

const emit = defineEmits<{
  (event: 'open', payload: { method: string, path: string }): void
}>()

const prefix = ref('/')
const wordlistText = ref(DEFAULT_WORDLIST.join('\n'))
const results = ref<FuzzResult[]>([])
const running = ref(false)
const total = ref(0)
const done = ref(0)
const showMisses = ref(false)
let timer: ReturnType<typeof setTimeout> | null = null

const target = computed(() => props.host || 'lab.local')
const visible = computed(() =>
  showMisses.value ? results.value : results.value.filter(r => r.klass !== 'miss')
)
const foundCount = computed(() => results.value.filter(r => r.klass !== 'miss').length)

const CLASS_LABEL = new Map<FuzzResult['klass'], string>([
  ['found', 'OK'],
  ['redirect', 'REDIR'],
  ['forbidden', 'AUTH'],
  ['error', 'ERRO'],
  ['miss', '404']
])

function classLabel(klass: FuzzResult['klass']): string {
  return CLASS_LABEL.get(klass) ?? '-'
}

function step(words: string[], index: number): void {
  if (index >= words.length) {
    running.value = false
    timer = null
    return
  }
  const path = fuzzPath(prefix.value, words[index] ?? '')
  const res = props.send({ method: 'GET', path })
  if (res) {
    results.value = [...results.value, {
      word: words[index] ?? '',
      path,
      status: res.status,
      klass: classifyStatus(res.status),
      size: res.body.length
    }]
  }
  done.value = index + 1
  timer = setTimeout(() => {
    step(words, index + 1)
  }, 30)
}

function run(): void {
  if (running.value) return
  const words = parseWordlist(wordlistText.value)
  results.value = []
  done.value = 0
  total.value = words.length
  if (!words.length) return
  running.value = true
  step(words, 0)
}

function stop(): void {
  if (timer) clearTimeout(timer)
  timer = null
  running.value = false
}

onBeforeUnmount(() => {
  if (timer) clearTimeout(timer)
})
</script>

<template>
  <div class="ef-fuzzer">
    <div class="ef-fuzzer__target">
      <UIcon
        name="i-lucide-radar"
        class="w-3.5 h-3.5 text-emerald-400/80"
      />
      <span>Alvo:</span>
      <span class="ef-fuzzer__host">https://{{ target }}</span>
    </div>

    <div class="ef-fuzzer__row">
      <label class="ef-fuzzer__field">
        <span class="ef-fuzzer__label">Prefixo</span>
        <input
          v-model="prefix"
          type="text"
          spellcheck="false"
          class="ef-fuzzer__input"
          placeholder="/"
        >
      </label>
      <button
        v-if="!running"
        type="button"
        class="ef-fuzzer__go"
        @click="run"
      >
        <UIcon
          name="i-lucide-radar"
          class="w-3.5 h-3.5"
        />
        Varrer
      </button>
      <button
        v-else
        type="button"
        class="ef-fuzzer__stop"
        @click="stop"
      >
        Parar
      </button>
    </div>

    <label class="ef-fuzzer__field">
      <span class="ef-fuzzer__label">Wordlist (uma por linha)</span>
      <textarea
        v-model="wordlistText"
        rows="4"
        spellcheck="false"
        class="ef-fuzzer__words"
      />
    </label>

    <div class="ef-fuzzer__bar">
      <span class="ef-fuzzer__progress">{{ done }}/{{ total }} - {{ foundCount }} achada(s)</span>
      <label class="ef-fuzzer__toggle">
        <input
          v-model="showMisses"
          type="checkbox"
        >
        mostrar 404
      </label>
    </div>

    <ul
      v-if="visible.length"
      class="ef-fuzzer__list"
    >
      <li
        v-for="r in visible"
        :key="r.path"
        class="ef-fuzzer__item"
        :class="`ef-fuzzer__item--${r.klass}`"
      >
        <span class="ef-fuzzer__status">{{ r.status }}</span>
        <span class="ef-fuzzer__tag">{{ classLabel(r.klass) }}</span>
        <button
          type="button"
          class="ef-fuzzer__path"
          :disabled="r.klass === 'miss'"
          title="Abrir no navegador"
          @click="emit('open', { method: 'GET', path: r.path })"
        >
          {{ r.path }}
        </button>
        <span class="ef-fuzzer__size">{{ r.size }}b</span>
      </li>
    </ul>
    <p
      v-else
      class="ef-fuzzer__empty"
    >
      Edite a wordlist e clique em Varrer para descobrir rotas. Clique numa rota achada para abrir no navegador.
    </p>
  </div>
</template>

<style scoped>
.ef-fuzzer {
  display: flex;
  flex-direction: column;
  gap: 10px;
  font-family: "Courier New", monospace;
  color: #d4ece0;
}

.ef-fuzzer__target {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 11px;
  color: #7f9a8e;
}

.ef-fuzzer__host {
  color: #cfe9dc;
}

.ef-fuzzer__row {
  display: flex;
  align-items: flex-end;
  gap: 8px;
}

.ef-fuzzer__field {
  display: flex;
  flex-direction: column;
  gap: 4px;
  flex: 1;
}

.ef-fuzzer__label {
  font-size: 11px;
  color: #7f9a8e;
}

.ef-fuzzer__input,
.ef-fuzzer__words {
  width: 100%;
  padding: 6px 8px;
  font-family: "Courier New", monospace;
  font-size: 12px;
  color: #d9f5e8;
  background: #0b1712;
  border: 1px solid #1f3a2d;
  border-radius: 4px;
  resize: vertical;
}

.ef-fuzzer__input:focus,
.ef-fuzzer__words:focus {
  outline: none;
  border-color: #2fae72;
}

.ef-fuzzer__go,
.ef-fuzzer__stop {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 6px 12px;
  font-size: 12px;
  font-weight: 700;
  border-radius: 4px;
  cursor: pointer;
  border: none;
}

.ef-fuzzer__go {
  color: #052b18;
  background: #22c55e;
}

.ef-fuzzer__go:hover {
  background: #34d873;
}

.ef-fuzzer__stop {
  color: #fff;
  background: #b4443a;
}

.ef-fuzzer__bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 11px;
  color: #7f9a8e;
}

.ef-fuzzer__toggle {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  cursor: pointer;
}

.ef-fuzzer__list {
  display: flex;
  flex-direction: column;
  gap: 3px;
  margin: 0;
  padding: 0;
  list-style: none;
  max-height: 14rem;
  overflow: auto;
}

.ef-fuzzer__item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 8px;
  font-size: 12px;
  background: #0d1f17;
  border-left: 3px solid #2b6b49;
}

.ef-fuzzer__item--redirect {
  border-left-color: #d7a32a;
}

.ef-fuzzer__item--forbidden {
  border-left-color: #d77a2a;
}

.ef-fuzzer__item--error {
  border-left-color: #b4443a;
}

.ef-fuzzer__item--miss {
  border-left-color: #3a4642;
  opacity: 0.6;
}

.ef-fuzzer__status {
  width: 2.4rem;
  font-weight: 700;
  color: #e9fff4;
}

.ef-fuzzer__tag {
  width: 3.2rem;
  font-size: 10px;
  letter-spacing: 0.06em;
  color: #8be6b6;
}

.ef-fuzzer__path {
  flex: 1;
  text-align: left;
  color: #9fe8c6;
  background: none;
  border: none;
  cursor: pointer;
  padding: 0;
  font-family: inherit;
  font-size: 12px;
  text-decoration: underline;
  text-underline-offset: 2px;
}

.ef-fuzzer__path:hover:not(:disabled) {
  color: #d9f5e8;
}

.ef-fuzzer__path:disabled {
  color: #6f8a7e;
  text-decoration: none;
  cursor: default;
}

.ef-fuzzer__size {
  font-size: 10px;
  color: #6f8a7e;
}

.ef-fuzzer__empty {
  font-size: 12px;
  color: #7f9a8e;
  line-height: 1.5;
}
</style>
