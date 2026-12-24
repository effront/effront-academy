<script setup lang="ts">
// Proxy - o canivete estilo Burp num app so, com abas no topo. Cada aba reusa o
// componente ja existente (Repeater/Intruder/Decoder/Comparer/Sitemap/
// Collaborator); nada do motor ou da seguranca do WebLab muda aqui, e todas as
// requisicoes continuam passando pelo mesmo VirtualServer em memoria.
import { ref } from 'vue'
import type { TerminalRouteInfo } from '~/lib/weblab/terminal'
import type { OobHit, TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  history: TranscriptEntry[]
  send: (req: VirtualRequest) => VirtualResponse | null
  routes: TerminalRouteInfo[]
  domain: string
  host: string
  hits: OobHit[]
}>()

const emit = defineEmits<{
  (event: 'open', payload: { method: string, path: string }): void
}>()

interface ProxyTab {
  id: string
  label: string
  icon: string
}

const TABS: ProxyTab[] = [
  { id: 'repeater', label: 'Repeater', icon: 'i-lucide-repeat' },
  { id: 'intruder', label: 'Intruder', icon: 'i-lucide-crosshair' },
  { id: 'decoder', label: 'Decoder', icon: 'i-lucide-binary' },
  { id: 'comparer', label: 'Comparer', icon: 'i-lucide-git-compare' },
  { id: 'sitemap', label: 'Sitemap', icon: 'i-lucide-network' },
  { id: 'collaborator', label: 'Collaborator', icon: 'i-lucide-radio' }
]

const active = ref('repeater')
</script>

<template>
  <div class="ef-proxy">
    <div
      class="ef-proxy__tabs"
      role="tablist"
      aria-label="Ferramentas do proxy"
    >
      <button
        v-for="tab in TABS"
        :key="tab.id"
        type="button"
        role="tab"
        :aria-selected="active === tab.id"
        class="ef-proxy__tab"
        :class="{ 'ef-proxy__tab--on': active === tab.id }"
        @click="active = tab.id"
      >
        <UIcon
          :name="tab.icon"
          class="w-3.5 h-3.5"
        />
        <span>{{ tab.label }}</span>
      </button>
    </div>

    <div class="ef-proxy__panel">
      <RepeaterApp
        v-if="active === 'repeater'"
        :history="props.history"
        :send="props.send"
        :host="props.host"
      />
      <IntruderApp
        v-else-if="active === 'intruder'"
        :send="props.send"
      />
      <DecoderApp v-else-if="active === 'decoder'" />
      <ComparerApp
        v-else-if="active === 'comparer'"
        :history="props.history"
      />
      <SitemapApp
        v-else-if="active === 'sitemap'"
        :routes="props.routes"
        :history="props.history"
        @open="emit('open', $event)"
      />
      <CollaboratorApp
        v-else-if="active === 'collaborator'"
        :domain="props.domain"
        :hits="props.hits"
      />
    </div>
  </div>
</template>

<style scoped>
.ef-proxy {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 0;
}

.ef-proxy__tabs {
  display: flex;
  flex-wrap: wrap;
  gap: 2px;
  padding-bottom: 6px;
  margin-bottom: 8px;
  border-bottom: 1px solid var(--ef-chrome-line, #3a414b);
}

.ef-proxy__tab {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 9px;
  font-size: 11px;
  font-weight: 600;
  color: #c7ccd3;
  background: #2b313a;
  border: 1px solid #3a414b;
  border-bottom: none;
  cursor: pointer;
}

.ef-proxy__tab:hover {
  color: #eef1f5;
  background: #343b45;
}

.ef-proxy__tab--on {
  color: #fff;
  background: #1f4fd0;
  border-color: #1f4fd0;
}

.ef-proxy__panel {
  flex: 1;
  min-height: 0;
  overflow: auto;
}
</style>
