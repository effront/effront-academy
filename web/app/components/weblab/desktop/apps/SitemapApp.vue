<script setup lang="ts">
// Sitemap do desktop retro: cruza as rotas declaradas no spec com os caminhos
// efetivamente visitados (historico do proxy). Clicar numa rota reabre no
// Navegador. So leitura - nenhum estado novo, nenhum acesso de rede.
import { computed } from 'vue'
import type { TerminalRouteInfo } from '~/lib/weblab/terminal'
import type { TranscriptEntry } from '~/lib/weblab/types'

const props = defineProps<{
  routes: TerminalRouteInfo[]
  history: TranscriptEntry[]
}>()

const emit = defineEmits<{
  (event: 'open', payload: { method: string, path: string }): void
}>()

function stripQuery(path: string): string {
  const q = path.indexOf('?')
  return q === -1 ? path : path.slice(0, q)
}

// Rotas do spec, ordenadas por caminho.
const specRoutes = computed(() =>
  [...props.routes].sort((a, b) => a.path.localeCompare(b.path))
)

// Caminhos concretos visitados (historico), com o ultimo status visto. Usa Map
// com chave "method path" para nao perder GET vs POST na mesma rota.
const visited = computed(() => {
  const seen = new Map<string, { method: string, path: string, status: number }>()
  for (const entry of props.history) {
    const path = stripQuery(entry.path)
    seen.set(`${entry.method} ${path}`, { method: entry.method, path, status: entry.status })
  }
  return [...seen.values()].sort((a, b) => a.path.localeCompare(b.path))
})

function statusTone(status: number): string {
  if (status >= 500) return 'text-red-300'
  if (status >= 400) return 'text-amber-300'
  if (status >= 300) return 'text-sky-300'
  return 'text-emerald-300'
}
</script>

<template>
  <div class="flex flex-col gap-4 text-xs">
    <section class="flex flex-col gap-1.5">
      <h3 class="font-semibold text-ef-secondary">
        Rotas do site ({{ specRoutes.length }})
      </h3>
      <ul class="flex flex-col gap-1">
        <li
          v-for="route in specRoutes"
          :key="route.path + route.methods.join()"
          class="flex items-center gap-2"
        >
          <span class="w-28 shrink-0 font-mono text-ef-subdued">{{ route.methods.join('|') }}</span>
          <button
            type="button"
            class="font-mono text-ef-secondary hover:text-emerald-300 transition-colors break-all text-left"
            @click="emit('open', { method: route.methods[0] ?? 'GET', path: route.path })"
          >
            {{ route.path }}
          </button>
        </li>
      </ul>
    </section>

    <section class="flex flex-col gap-1.5">
      <h3 class="font-semibold text-ef-secondary">
        Visitadas ({{ visited.length }})
      </h3>
      <p
        v-if="!visited.length"
        class="text-ef-subdued"
      >
        Nenhuma requisição ainda. Navegue pelo site para preencher o mapa.
      </p>
      <ul
        v-else
        class="flex flex-col gap-1"
      >
        <li
          v-for="hit in visited"
          :key="hit.method + hit.path"
          class="flex items-center gap-2"
        >
          <span class="w-12 shrink-0 font-mono text-ef-subdued">{{ hit.method }}</span>
          <span
            class="w-10 shrink-0 font-mono"
            :class="statusTone(hit.status)"
          >{{ hit.status }}</span>
          <button
            type="button"
            class="font-mono text-ef-secondary hover:text-emerald-300 transition-colors break-all text-left"
            @click="emit('open', { method: hit.method, path: hit.path })"
          >
            {{ hit.path }}
          </button>
        </li>
      </ul>
    </section>
  </div>
</template>
