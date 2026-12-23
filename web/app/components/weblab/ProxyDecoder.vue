<script setup lang="ts">
// Decoder do proxy didatico: encode/decode local de Base64, URL e HTML. Tudo
// client-side e puro (lib/weblab/codec), sem rede. A saida e sempre texto, nunca
// renderizada como HTML.
import { applyCodec, codecOps } from '~/lib/weblab/codec'

const ops = codecOps()
const activeOp = ref(ops[0]?.id ?? 'base64')
const input = ref('')
const output = ref('')
const errorMsg = ref('')

function run(mode: 'encode' | 'decode') {
  const result = applyCodec(activeOp.value, mode, input.value)
  if (result.ok) {
    output.value = result.value
    errorMsg.value = ''
  } else {
    output.value = ''
    errorMsg.value = result.error
  }
}

function swap() {
  input.value = output.value
  output.value = ''
  errorMsg.value = ''
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <div class="flex flex-wrap items-center gap-2">
      <button
        v-for="op in ops"
        :key="op.id"
        type="button"
        class="px-2.5 py-1 rounded-md border text-xs font-medium transition-colors"
        :class="op.id === activeOp
          ? 'border-emerald-500/40 bg-emerald-500/10 text-emerald-300'
          : 'border-ef-primary bg-ef-container-inset text-ef-subdued hover:text-ef-secondary'"
        @click="activeOp = op.id"
      >
        {{ op.label }}
      </button>
    </div>

    <label class="flex flex-col gap-1.5">
      <span class="text-xs font-medium text-ef-subdued">Entrada</span>
      <textarea
        v-model="input"
        rows="4"
        spellcheck="false"
        class="w-full rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-xs text-ef-secondary resize-y focus:outline-none focus:border-emerald-500/40"
        placeholder="Cole aqui o texto para codificar ou decodificar"
      />
    </label>

    <div class="flex flex-wrap items-center gap-2">
      <button
        type="button"
        class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-emerald-500/90 text-xs font-semibold text-emerald-950 hover:bg-emerald-400 transition-colors"
        @click="run('encode')"
      >
        <UIcon
          name="i-lucide-lock"
          class="w-3.5 h-3.5"
        />
        Encode
      </button>
      <button
        type="button"
        class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md border border-ef-primary bg-ef-container-inset text-xs font-semibold text-ef-secondary hover:text-ef-primary transition-colors"
        @click="run('decode')"
      >
        <UIcon
          name="i-lucide-unlock"
          class="w-3.5 h-3.5"
        />
        Decode
      </button>
      <button
        type="button"
        class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md text-xs font-medium text-ef-subdued hover:text-ef-secondary transition-colors"
        title="Mover a saída para a entrada"
        @click="swap"
      >
        <UIcon
          name="i-lucide-arrow-up"
          class="w-3.5 h-3.5"
        />
        Usar saída como entrada
      </button>
    </div>

    <p
      v-if="errorMsg"
      class="text-xs text-red-300"
    >
      {{ errorMsg }}
    </p>

    <label class="flex flex-col gap-1.5">
      <span class="text-xs font-medium text-ef-subdued">Saída</span>
      <textarea
        :value="output"
        rows="4"
        readonly
        spellcheck="false"
        class="w-full rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-xs text-ef-secondary resize-y focus:outline-none"
        placeholder="O resultado aparece aqui"
      />
    </label>
  </div>
</template>
