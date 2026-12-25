<script setup lang="ts">
// Borp - o proxy estilo Burp num app so, com uma barra de toggles no topo e
// abas. A aba Proxy tem as sub-abas HTTP history (tabela cronologica) e
// Intercept (fila de requisicoes retidas). As demais abas reusam os componentes
// que ja existem (Repeater/Intruder/Decoder/Comparer/Sitemap/Collaborator).
// Nada do motor ou da seguranca do WebLab muda aqui: TODA requisicao continua
// passando pelo mesmo VirtualServer em memoria.
import { computed, ref } from 'vue'
import type { TerminalRouteInfo } from '~/lib/weblab/terminal'
import type { PendingIntercept } from '~/composables/useProxyTools'
import type { OobHit, TranscriptEntry, VirtualRequest, VirtualResponse } from '~/lib/weblab/types'

const props = defineProps<{
  history: TranscriptEntry[]
  send: (req: VirtualRequest, source?: string) => VirtualResponse | null
  routes: TerminalRouteInfo[]
  domain: string
  host: string
  hits: OobHit[]
  recording: boolean
  interceptOn: boolean
  pendingIntercepts: PendingIntercept[]
  evidence: TranscriptEntry[]
  clearHistory: () => void
  forwardIntercept: (id: string, editedReq?: VirtualRequest) => void
  dropIntercept: (id: string) => void
  addEvidence: (entry: TranscriptEntry) => void
  removeEvidence: (id: string) => void
}>()

const emit = defineEmits<{
  (event: 'open', payload: { method: string, path: string }): void
  (event: 'toggleRecording' | 'toggleIntercept'): void
}>()

interface ProxyTab {
  id: string
  label: string
  icon: string
}

const TABS: ProxyTab[] = [
  { id: 'proxy', label: 'Proxy', icon: 'i-lucide-shield' },
  { id: 'repeater', label: 'Repeater', icon: 'i-lucide-repeat' },
  { id: 'intruder', label: 'Intruder', icon: 'i-lucide-crosshair' },
  { id: 'decoder', label: 'Decoder', icon: 'i-lucide-binary' },
  { id: 'comparer', label: 'Comparer', icon: 'i-lucide-git-compare' },
  { id: 'sitemap', label: 'Sitemap', icon: 'i-lucide-network' },
  { id: 'collaborator', label: 'Collaborator', icon: 'i-lucide-radio' },
  { id: 'evidence', label: 'Evidence', icon: 'i-lucide-flag' }
]

const active = ref('proxy')
const proxySub = ref<'history' | 'intercept'>('history')

// Sementes enviadas pela aba HTTP history para as ferramentas.
const repeaterSeed = ref<TranscriptEntry | null>(null)
const intruderSeed = ref<TranscriptEntry | null>(null)
const comparerSeedId = ref('')

const pendingCount = computed(() => props.pendingIntercepts.length)

// Origem carimbada no historico: Repeater e Intruder usam o mesmo send do
// runner, trocando so o rotulo de origem.
function sendRepeater(req: VirtualRequest): VirtualResponse | null {
  return props.send(req, 'Repeater')
}

function sendIntruder(req: VirtualRequest): VirtualResponse | null {
  return props.send(req, 'Intruder')
}

function toRepeater(entry: TranscriptEntry): void {
  repeaterSeed.value = entry
  active.value = 'repeater'
}

function toIntruder(entry: TranscriptEntry): void {
  intruderSeed.value = entry
  active.value = 'intruder'
}

function toComparer(entry: TranscriptEntry): void {
  comparerSeedId.value = entry.id
  active.value = 'comparer'
}

function openEvidence(): void {
  active.value = 'evidence'
}
</script>

<template>
  <div class="ef-proxy">
    <div class="ef-proxy__toolbar">
      <button
        type="button"
        class="ef-proxy__toggle"
        :class="{ 'ef-proxy__toggle--on': recording }"
        :aria-pressed="recording"
        @click="emit('toggleRecording')"
      >
        <span class="ef-proxy__dot" />
        Proxy {{ recording ? 'on' : 'off' }}
      </button>
      <button
        type="button"
        class="ef-proxy__toggle"
        :class="{ 'ef-proxy__toggle--on': interceptOn }"
        :aria-pressed="interceptOn"
        @click="emit('toggleIntercept')"
      >
        <UIcon
          name="i-lucide-pause"
          class="w-3.5 h-3.5"
        />
        Intercept {{ interceptOn ? 'on' : 'off' }}
      </button>
      <button
        type="button"
        class="ef-proxy__evidence-count"
        @click="openEvidence"
      >
        <UIcon
          name="i-lucide-flag"
          class="w-3.5 h-3.5"
        />
        {{ evidence.length }} Evidence
      </button>
    </div>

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
        <span
          v-if="tab.id === 'evidence' && evidence.length"
          class="ef-proxy__badge"
        >{{ evidence.length }}</span>
        <span
          v-else-if="tab.id === 'proxy' && pendingCount"
          class="ef-proxy__badge ef-proxy__badge--hold"
        >{{ pendingCount }}</span>
      </button>
    </div>

    <div class="ef-proxy__panel">
      <div v-if="active === 'proxy'">
        <div
          class="ef-proxy__subtabs"
          role="tablist"
          aria-label="Sub-abas do proxy"
        >
          <button
            type="button"
            role="tab"
            :aria-selected="proxySub === 'history'"
            class="ef-proxy__subtab"
            :class="{ 'ef-proxy__subtab--on': proxySub === 'history' }"
            @click="proxySub = 'history'"
          >
            HTTP history
          </button>
          <button
            type="button"
            role="tab"
            :aria-selected="proxySub === 'intercept'"
            class="ef-proxy__subtab"
            :class="{ 'ef-proxy__subtab--on': proxySub === 'intercept' }"
            @click="proxySub = 'intercept'"
          >
            Intercept
            <span
              v-if="pendingCount"
              class="ef-proxy__badge ef-proxy__badge--hold"
            >{{ pendingCount }}</span>
          </button>
        </div>

        <ProxyHttpHistory
          v-if="proxySub === 'history'"
          :history="props.history"
          :host="props.host"
          @clear="props.clearHistory()"
          @to-repeater="toRepeater"
          @to-intruder="toIntruder"
          @to-comparer="toComparer"
          @keep-evidence="props.addEvidence($event)"
        />
        <ProxyInterceptQueue
          v-else
          :enabled="props.interceptOn"
          :pending="props.pendingIntercepts"
          :forward="props.forwardIntercept"
          :drop="props.dropIntercept"
        />
      </div>

      <RepeaterApp
        v-else-if="active === 'repeater'"
        :history="props.history"
        :send="sendRepeater"
        :host="props.host"
        :seed="repeaterSeed"
      />
      <IntruderApp
        v-else-if="active === 'intruder'"
        :send="sendIntruder"
        :seed="intruderSeed"
      />
      <DecoderApp v-else-if="active === 'decoder'" />
      <ComparerApp
        v-else-if="active === 'comparer'"
        :history="props.history"
        :seed-id="comparerSeedId"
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
      <ProxyEvidence
        v-else-if="active === 'evidence'"
        :evidence="props.evidence"
        :host="props.host"
        :remove="props.removeEvidence"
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

.ef-proxy__toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px;
  padding-bottom: 6px;
  margin-bottom: 6px;
}

.ef-proxy__toggle {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 3px 9px;
  font-size: 11px;
  font-weight: 600;
  color: #c7ccd3;
  background: #2b313a;
  border: 1px solid #3a414b;
  border-radius: 4px;
  cursor: pointer;
}

.ef-proxy__toggle--on {
  color: #d9f5e8;
  background: #14442e;
  border-color: #2b6b49;
}

.ef-proxy__dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #6b7682;
}

.ef-proxy__toggle--on .ef-proxy__dot {
  background: #22ff6a;
  box-shadow: 0 0 6px rgba(34, 255, 106, 0.8);
}

.ef-proxy__evidence-count {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  margin-left: auto;
  padding: 3px 9px;
  font-size: 11px;
  font-weight: 600;
  color: #f3d79a;
  background: #2b313a;
  border: 1px solid #6b5a2a;
  border-radius: 4px;
  cursor: pointer;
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

.ef-proxy__badge {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 15px;
  height: 15px;
  padding: 0 3px;
  font-size: 10px;
  font-weight: 700;
  color: #052b18;
  background: #f3d79a;
  border-radius: 8px;
}

.ef-proxy__badge--hold {
  color: #2b1a00;
  background: #f0a63a;
}

.ef-proxy__subtabs {
  display: flex;
  gap: 2px;
  margin-bottom: 10px;
}

.ef-proxy__subtab {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 11px;
  font-size: 11px;
  font-weight: 600;
  color: #c7ccd3;
  background: #20262e;
  border: 1px solid #3a414b;
  border-radius: 4px;
  cursor: pointer;
}

.ef-proxy__subtab--on {
  color: #fff;
  background: #343b45;
  border-color: #566070;
}

.ef-proxy__panel {
  flex: 1;
  min-height: 0;
  overflow: auto;
}
</style>
