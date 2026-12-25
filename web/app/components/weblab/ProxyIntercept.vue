<script setup lang="ts">
// Intercept do proxy didatico: quando ligado, segura a proxima navegacao do
// navegador virtual (clique em link ou submit de form) ANTES de ir ao motor,
// deixando editar metodo/path/corpo e entao Encaminhar ou Descartar. Reusa o
// bridge postMessage ja existente (o runner so adia a chamada a navigate).
import type { VirtualRequest } from '~/lib/weblab/types'
import { draftFromRequest, draftToRequest, type DraftRequest } from '~/lib/weblab/proxyKit'

const props = defineProps<{
  enabled: boolean
  pending: VirtualRequest | null
}>()

const emit = defineEmits<{
  toggle: [value: boolean]
  forward: [req: VirtualRequest]
  drop: []
}>()

const draft = ref<DraftRequest>({ method: 'GET', path: '/', bodyText: '' })
const methods = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE']

watch(() => props.pending, (req) => {
  if (req) draft.value = draftFromRequest(req)
}, { immediate: true })

function forward() {
  emit('forward', draftToRequest(draft.value))
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <label class="flex items-center justify-between gap-3 rounded-lg border border-ef-primary bg-ef-container-inset px-3 py-2.5">
      <span class="flex flex-col">
        <span class="text-xs font-semibold text-ef-secondary">Interceptação</span>
        <span class="text-[11px] text-ef-subdued">Segura a próxima navegação para edição antes de enviar.</span>
      </span>
      <input
        type="checkbox"
        :checked="enabled"
        class="h-4 w-4 accent-emerald-500"
        @change="emit('toggle', ($event.target as HTMLInputElement).checked)"
      >
    </label>

    <EfEmptyState
      v-if="enabled && !pending"
      icon="i-lucide-pause"
      title="Aguardando navegação"
      description="Clique em um link ou envie um formulário no navegador virtual. A requisição vai parar aqui para você editar."
    />
    <EfEmptyState
      v-else-if="!enabled"
      icon="i-lucide-play"
      title="Interceptação desligada"
      description="Ligue a interceptação acima para segurar e editar as requisições antes de enviá-las ao servidor."
    />
    <div
      v-else
      class="flex flex-col gap-3"
    >
      <div class="flex gap-2">
        <select
          v-model="draft.method"
          class="rounded-lg border border-ef-primary bg-ef-container-inset px-2 py-1.5 font-mono text-xs text-ef-secondary focus:outline-none focus:border-emerald-500/40"
        >
          <option
            v-for="m in methods"
            :key="m"
            :value="m"
          >
            {{ m }}
          </option>
        </select>
        <input
          v-model="draft.path"
          type="text"
          spellcheck="false"
          class="flex-1 rounded-lg border border-ef-primary bg-ef-container-inset px-2.5 py-1.5 font-mono text-xs text-ef-secondary focus:outline-none focus:border-emerald-500/40"
        >
      </div>
      <label class="flex flex-col gap-1.5">
        <span class="text-xs font-medium text-ef-subdued">Corpo (uma linha chave=valor)</span>
        <textarea
          v-model="draft.bodyText"
          rows="3"
          spellcheck="false"
          class="w-full rounded-lg border border-ef-primary bg-ef-container-inset p-2.5 font-mono text-xs text-ef-secondary resize-y focus:outline-none focus:border-emerald-500/40"
        />
      </label>
      <div class="flex items-center gap-2">
        <button
          type="button"
          class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md bg-emerald-500/90 text-xs font-semibold text-emerald-950 hover:bg-emerald-400 transition-colors"
          @click="forward"
        >
          <UIcon
            name="i-lucide-send"
            class="w-3.5 h-3.5"
          />
          Encaminhar
        </button>
        <button
          type="button"
          class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-md border border-ef-primary bg-ef-container-inset text-xs font-semibold text-red-300 hover:text-red-200 transition-colors"
          @click="emit('drop')"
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
