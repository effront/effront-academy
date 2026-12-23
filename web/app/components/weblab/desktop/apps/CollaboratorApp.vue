<script setup lang="ts">
// Collaborator do desktop retro: mostra o dominio OOB desta sessao e os hits
// recebidos. Modela SSRF/vulns cegas - quando um handler do lab busca uma URL
// que voce controla, o acesso aparece aqui. Tudo em memoria, sem rede real.
import { ref } from 'vue'
import type { OobHit } from '~/lib/weblab/types'

defineProps<{
  domain: string
  hits: OobHit[]
}>()

const copied = ref(false)

function copyDomain(value: string): void {
  const clip = globalThis.navigator?.clipboard
  if (!clip) return
  clip.writeText(value)
    .then(() => {
      copied.value = true
      setTimeout(() => {
        copied.value = false
      }, 1500)
    })
    .catch(() => {
      copied.value = false
    })
}
</script>

<template>
  <div class="flex flex-col gap-3 text-xs">
    <p class="text-ef-subdued leading-relaxed">
      Este é o seu domínio de collaborator. Faça o alvo buscar uma URL apontando
      para ele (num campo de webhook, importação ou preview de link) e os acessos
      cegos aparecem abaixo.
    </p>

    <div class="flex items-center gap-2">
      <code class="flex-1 rounded-md border border-ef-primary bg-ef-container-inset px-2.5 py-1.5 font-mono text-emerald-300 break-all">
        {{ domain || '...' }}
      </code>
      <button
        type="button"
        class="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-md border border-ef-primary bg-ef-container-inset font-medium text-ef-secondary hover:text-ef-primary transition-colors"
        title="Copiar domínio"
        @click="copyDomain(domain)"
      >
        <UIcon
          :name="copied ? 'i-lucide-check' : 'i-lucide-copy'"
          class="w-3.5 h-3.5"
        />
        {{ copied ? 'Copiado' : 'Copiar' }}
      </button>
    </div>

    <div class="flex flex-col gap-1.5">
      <h3 class="font-semibold text-ef-secondary">
        Hits ({{ hits.length }})
      </h3>
      <p
        v-if="!hits.length"
        class="text-ef-subdued"
      >
        Nenhum acesso ainda. Aguardando interações com o seu domínio.
      </p>
      <ul
        v-else
        class="flex flex-col gap-1"
      >
        <li
          v-for="hit in hits"
          :key="hit.seq"
          class="flex items-center gap-2 font-mono"
        >
          <span class="w-8 shrink-0 text-ef-subdued">#{{ hit.seq }}</span>
          <span class="rounded bg-emerald-500/10 px-1.5 py-0.5 text-emerald-300">{{ hit.label }}</span>
          <span class="text-ef-secondary break-all">{{ hit.host }}{{ hit.path }}</span>
        </li>
      </ul>
    </div>
  </div>
</template>
