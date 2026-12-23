<script setup lang="ts">
// RetroDesktop - casca de "mini PC" retro por cima do WebLab.
//
// Visual inspirado no projeto my-personal-computer de Stefani Marchi
// (stefani16bit), licenca MIT. Nenhum codigo foi copiado: o CSS retro e proprio
// e escopado a .ef-desktop para nao vazar pro resto da app.
//
// Esta e apenas a casca (window manager). O motor declarativo e TODA a seguranca
// do WebLab (iframe sandbox/nonce, sanitizacao, allowlist de handlers) ficam
// intactos: aqui so orquestramos janelas sobre os componentes que ja existem.
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import type { DesktopWindow } from '~/composables/useWindowManager'
import type { TerminalRouteInfo } from '~/lib/weblab/terminal'
import type { VirtualRequest } from '~/lib/weblab/types'
import { DESKTOP_APPS, appCatalog } from './catalog'

const props = defineProps<{
  slug: string
  lessonHashid?: string
}>()

const {
  spec,
  history,
  currentResponse,
  currentPath,
  loading,
  error,
  hostname,
  title,
  collaboratorDomain,
  collaboratorHits,
  init,
  navigate,
  send,
  reset
} = useWebLab(props.slug)

const storageKey = `effront-weblab-desktop-${props.lessonHashid ?? 'lesson'}-${props.slug}`
const wm = useWindowManager(storageKey, appCatalog())

const areaRef = ref<HTMLElement | null>(null)
const bounds = ref({ w: 960, h: 560 })
const crtOn = ref(false)
const aboutOpen = ref(false)

function measure(): void {
  const el = areaRef.value
  if (!el) return
  bounds.value = { w: el.clientWidth, h: el.clientHeight }
}

const activeId = computed<string | null>(() => {
  let top: DesktopWindow | null = null
  for (const win of wm.windows.value) {
    if (win.minimized) continue
    if (!top || win.z > top.z) top = win
  }
  return top?.id ?? null
})

const terminalRoutes = computed<TerminalRouteInfo[]>(() => {
  const list = spec.value?.routes ?? []
  return list.map(route => ({
    methods: Array.isArray(route.method) ? route.method : [route.method],
    path: route.path
  }))
})

const objectives = computed(() => spec.value?.objectives ?? [])

function onNavigate(payload: { method: string, path: string, body?: Record<string, string> }): void {
  navigate(payload.method, payload.path, payload.body)
}

// Sitemap pede para abrir uma rota: navega e garante o Navegador aberto.
function onSitemapOpen(payload: { method: string, path: string }): void {
  navigate(payload.method, payload.path)
  wm.open('browser')
}

function sendRequest(req: VirtualRequest) {
  return send(req)
}

function bootDefaults(): void {
  measure()
  wm.restore()
  if (!wm.windows.value.length) {
    wm.open('browser')
    wm.open('objectives')
  }
}

function onAboutKeydown(e: KeyboardEvent): void {
  if (e.key === 'Escape' && aboutOpen.value) aboutOpen.value = false
}

onMounted(() => {
  init()
    .then(bootDefaults)
    .catch(() => bootDefaults())
  window.addEventListener('resize', measure)
  window.addEventListener('keydown', onAboutKeydown)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', measure)
  window.removeEventListener('keydown', onAboutKeydown)
})
</script>

<template>
  <div
    class="ef-desktop"
    :class="{ 'ef-desktop--crt': crtOn }"
  >
    <div
      ref="areaRef"
      class="ef-desktop__area"
    >
      <div
        v-if="error"
        class="ef-desktop__notice ef-desktop__notice--error"
      >
        {{ error }}
      </div>
      <div
        v-else-if="loading"
        class="ef-desktop__notice"
      >
        Inicializando o ambiente...
      </div>

      <template v-else>
        <ul class="ef-desktop__icons">
          <li
            v-for="app in DESKTOP_APPS"
            :key="app.id"
          >
            <DesktopIcon
              :icon="app.icon"
              :label="app.title"
              @open="wm.open(app.id)"
            />
          </li>
        </ul>

        <RetroWindow
          v-for="win in wm.windows.value"
          v-show="!win.minimized"
          :key="win.id"
          :win="win"
          :active="win.id === activeId"
          :bounds="bounds"
          @focus="wm.focus(win.id)"
          @close="wm.close(win.id)"
          @minimize="wm.minimize(win.id)"
          @maximize="wm.toggleMaximize(win.id)"
          @move="(x, y) => wm.move(win.id, x, y)"
          @moveend="wm.persist()"
          @resize="(w, h) => wm.resize(win.id, w, h)"
          @resizeend="wm.persist()"
        >
          <BrowserApp
            v-if="win.appId === 'browser'"
            :response="currentResponse"
            :hostname="hostname"
            :path="currentPath"
            @navigate="onNavigate"
          />
          <RepeaterApp
            v-else-if="win.appId === 'repeater'"
            :history="history"
            :send="sendRequest"
          />
          <IntruderApp
            v-else-if="win.appId === 'intruder'"
            :send="sendRequest"
          />
          <DecoderApp v-else-if="win.appId === 'decoder'" />
          <ComparerApp
            v-else-if="win.appId === 'comparer'"
            :history="history"
          />
          <SitemapApp
            v-else-if="win.appId === 'sitemap'"
            :routes="terminalRoutes"
            :history="history"
            @open="onSitemapOpen"
          />
          <CollaboratorApp
            v-else-if="win.appId === 'collaborator'"
            :domain="collaboratorDomain"
            :hits="collaboratorHits"
          />
          <TerminalApp
            v-else-if="win.appId === 'terminal'"
            :send="sendRequest"
            :reset="reset"
            :routes="terminalRoutes"
            :hostname="hostname"
          />
          <ObjectivesApp
            v-else-if="win.appId === 'objectives'"
            :objectives="objectives"
          />
        </RetroWindow>

        <p class="ef-desktop__credit">
          Visual inspirado no projeto de Stefani Marchi - stefani16bit, MIT
        </p>

        <div
          v-if="aboutOpen"
          class="ef-desktop__about-backdrop"
          @click="aboutOpen = false"
        />

        <div
          v-if="aboutOpen"
          class="ef-desktop__about"
          role="dialog"
          aria-modal="true"
          aria-label="Sobre o desktop retro"
        >
          <p class="ef-desktop__about-title">
            {{ title || 'WebLab' }} - desktop retro
          </p>
          <p class="ef-desktop__about-text">
            Um mini ambiente de desktop por cima do WebLab da Effront Academy. O
            motor e a segurança do laboratório ficam intactos - isto é só a casca.
          </p>
          <p class="ef-desktop__about-text">
            Visual inspirado no projeto my-personal-computer de Stefani Marchi
            (stefani16bit), sob licença MIT. CSS próprio e escopado, nenhum código
            copiado.
          </p>
          <button
            type="button"
            class="ef-desktop__about-close"
            @click="aboutOpen = false"
          >
            Fechar
          </button>
        </div>
      </template>
    </div>

    <RetroTaskbar
      v-if="!loading && !error"
      :windows="wm.windows.value"
      :apps="DESKTOP_APPS"
      :crt-on="crtOn"
      :active-id="activeId"
      @open="wm.open($event)"
      @focus-window="wm.focus($event)"
      @reset="reset"
      @toggle-crt="crtOn = !crtOn"
      @about="aboutOpen = true"
    />
  </div>
</template>

<style scoped>
.ef-desktop {
  position: relative;
  display: flex;
  flex-direction: column;
  height: 640px;
  max-height: 80vh;
  overflow: hidden;
  border: 2px solid;
  border-color: #3b5b4d #07100c #07100c #3b5b4d;
  background: #0b1511;
  font-family: "Segoe UI", system-ui, sans-serif;
}

.ef-desktop__area {
  position: relative;
  flex: 1;
  min-height: 0;
  overflow: hidden;
  background:
    radial-gradient(circle at 20% 15%, rgba(15, 107, 69, 0.28), transparent 45%),
    radial-gradient(circle at 85% 80%, rgba(10, 60, 40, 0.35), transparent 50%),
    linear-gradient(160deg, #0a1812 0%, #06100b 100%);
}

.ef-desktop__area::before {
  content: "";
  position: absolute;
  inset: 0;
  pointer-events: none;
  background-image:
    linear-gradient(rgba(60, 120, 90, 0.05) 1px, transparent 1px),
    linear-gradient(90deg, rgba(60, 120, 90, 0.05) 1px, transparent 1px);
  background-size: 24px 24px;
}

.ef-desktop__icons {
  position: absolute;
  top: 12px;
  left: 12px;
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin: 0;
  padding: 0;
  list-style: none;
  z-index: 1;
}

.ef-desktop__notice {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
  font-family: "Courier New", monospace;
  font-size: 13px;
  color: #8be6b6;
  text-align: center;
}

.ef-desktop__notice--error {
  color: #f1a0a0;
}

.ef-desktop__credit {
  position: absolute;
  right: 8px;
  bottom: 6px;
  font-family: "Courier New", monospace;
  font-size: 10px;
  color: rgba(139, 230, 182, 0.4);
  pointer-events: none;
  user-select: none;
}

.ef-desktop__about-backdrop {
  position: absolute;
  inset: 0;
  z-index: 8999;
  background: rgba(0, 0, 0, 0.35);
}

.ef-desktop__about {
  position: absolute;
  top: 50%;
  left: 50%;
  width: min(360px, 90%);
  transform: translate(-50%, -50%);
  padding: 16px;
  z-index: 9000;
  background: #11201a;
  border: 2px solid;
  border-color: #4f7a66 #07100c #07100c #4f7a66;
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.6);
}

.ef-desktop__about-title {
  font-family: "Courier New", monospace;
  font-size: 13px;
  font-weight: 700;
  color: #58d39c;
  margin-bottom: 8px;
}

.ef-desktop__about-text {
  font-size: 12px;
  line-height: 1.55;
  color: #cfe6da;
  margin-bottom: 8px;
}

.ef-desktop__about-close {
  margin-top: 4px;
  padding: 5px 14px;
  font-size: 12px;
  font-weight: 700;
  color: #e9fff4;
  background: #0f6b45;
  border: 2px solid;
  border-color: #58d39c #06351f #06351f #58d39c;
  cursor: pointer;
}

.ef-desktop--crt .ef-desktop__area::after {
  content: "";
  position: absolute;
  inset: 0;
  pointer-events: none;
  z-index: 8000;
  background: repeating-linear-gradient(
    to bottom,
    rgba(0, 0, 0, 0.14) 0,
    rgba(0, 0, 0, 0.14) 1px,
    transparent 2px,
    transparent 3px
  );
}
</style>
