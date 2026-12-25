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
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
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
  completedObjectives,
  collaboratorDomain,
  collaboratorHits,
  recording,
  interceptOn,
  pendingIntercepts,
  evidence,
  clearHistory,
  forwardIntercept,
  dropIntercept,
  addEvidence,
  removeEvidence,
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
const toast = ref('')
let toastTimer: ReturnType<typeof setTimeout> | null = null
// Monitor desligado -> clique pra ligar. Esconde o delay do init(): os dados
// carregam em segundo plano enquanto a tela de power esta na frente, e o boot e
// so uma animacao curta disparada pelo clique.
const powered = ref(false)
const booting = ref(false)
let bootTimer: ReturnType<typeof setTimeout> | null = null

function powerOn(): void {
  if (powered.value || booting.value) return
  booting.value = true
  bootTimer = setTimeout(() => {
    booting.value = false
    powered.value = true
    void nextTick(() => {
      measure()
      fitWindows()
    })
  }, 900)
}

// Botao de power fixo na moldura: liga (com boot) ou desliga direto, voltando o
// monitor ao standby sem reinicializar o motor.
function togglePower(): void {
  if (booting.value) return
  if (powered.value) {
    powered.value = false
    return
  }
  powerOn()
}

function flashToast(message: string): void {
  toast.value = message
  if (toastTimer) clearTimeout(toastTimer)
  toastTimer = setTimeout(() => {
    toast.value = ''
  }, 1800)
}

// "Reiniciar lab": zera o motor (sessao/dados), traz o Navegador pra frente pra
// mostrar o estado limpo e avisa, pra deixar claro que algo aconteceu mesmo que
// a tela de destino (login pre-preenchido) pareca igual.
function onReset(): void {
  reset()
  wm.closeAll()
  wm.open('objectives')
  flashToast('Lab reiniciado')
}

function measure(): void {
  const el = areaRef.value
  if (!el) return
  bounds.value = { w: el.clientWidth, h: el.clientHeight }
  fitWindows()
}

// Mantem toda janela dentro da area visivel: encolhe o que for maior que o
// desktop e traz de volta o que estiver vazando (ex.: geometria salva de uma
// tela mais larga). So mexe no que precisa, nunca nas maximizadas.
function fitWindows(): void {
  const { w: bw, h: bh } = bounds.value
  if (bw <= 0 || bh <= 0) return
  for (const win of wm.windows.value) {
    if (win.maximized) continue
    const nw = Math.min(win.w, bw)
    const nh = Math.min(win.h, bh)
    if (nw !== win.w || nh !== win.h) wm.resize(win.id, nw, nh)
    const nx = Math.min(win.x, Math.max(0, bw - nw))
    const ny = Math.min(win.y, Math.max(0, bh - nh))
    if (nx !== win.x || ny !== win.y) wm.move(win.id, nx, ny)
  }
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
const services = computed(() => spec.value?.site.services ?? [])

// Avisa quando um novo objetivo e concluido (o estado vem derivado do historico).
watch(() => completedObjectives.value.size, (now, prev) => {
  if (now > (prev ?? 0)) flashToast('Objetivo concluído')
})

function onNavigate(payload: { method: string, path: string, body?: Record<string, string> }): void {
  navigate(payload.method, payload.path, payload.body)
}

// Sitemap pede para abrir uma rota: navega e garante o Navegador aberto.
function onSitemapOpen(payload: { method: string, path: string }): void {
  navigate(payload.method, payload.path)
  wm.open('browser')
}

// Wrappers de origem: cada ferramenta carimba a sua no historico do proxy.
function sendFromFuzzer(req: VirtualRequest) {
  return send(req, 'Fuzzer')
}

function sendFromTerminal(req: VirtualRequest) {
  return send(req, 'Terminal')
}

function toggleRecording(): void {
  recording.value = !recording.value
}

function toggleIntercept(): void {
  interceptOn.value = !interceptOn.value
}

function bootDefaults(): void {
  measure()
  wm.restore()
  // Lab novo abre so com os Objetivos; o aluno abre as ferramentas (Navegador,
  // Proxy, Fuzzer, Scanner) pelos icones ou pelo menu Iniciar.
  if (!wm.windows.value.length) {
    wm.open('objectives')
  }
  fitWindows()
}

function onAboutKeydown(e: KeyboardEvent): void {
  if (e.key === 'Escape' && aboutOpen.value) aboutOpen.value = false
}

onMounted(() => {
  init()
    .then(bootDefaults)
    .catch(() => { bootDefaults() })
  window.addEventListener('resize', measure)
  window.addEventListener('keydown', onAboutKeydown)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', measure)
  window.removeEventListener('keydown', onAboutKeydown)
  if (toastTimer) clearTimeout(toastTimer)
  if (bootTimer) clearTimeout(bootTimer)
})
</script>

<template>
  <div
    class="ef-desktop"
    :class="{ 'ef-desktop--crt': crtOn }"
  >
    <!-- Moldura do monitor CRT: casca permanente. A tela mostra o standby quando
         desligado e o desktop inteiro quando ligado. -->
    <div class="ef-crt">
      <div
        class="ef-crt__screen"
        :class="{ 'ef-crt__screen--off': !powered, 'ef-crt__screen--booting': booting }"
      >
        <!-- Desligado / ligando -->
        <div
          v-if="!powered"
          class="ef-crt__standby-wrap"
        >
          <div
            v-if="booting"
            class="ef-crt__boot"
          >
            <p class="ef-crt__boot-line">
              Effront WebLab BIOS v1.0
            </p>
            <p class="ef-crt__boot-line ef-crt__boot-line--dim">
              Inicializando ambiente...
            </p>
          </div>
          <p
            v-else
            class="ef-crt__standby"
          >
            Clique no botão de power para ligar o laboratório
          </p>
        </div>

        <!-- Ligado: o desktop dentro da tela -->
        <div
          v-else
          class="ef-crt__inner"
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
                    :icon-img="app.iconImg"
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
                <ProxyApp
                  v-else-if="win.appId === 'proxy'"
                  :history="history"
                  :send="send"
                  :routes="terminalRoutes"
                  :domain="collaboratorDomain"
                  :host="hostname"
                  :hits="collaboratorHits"
                  :recording="recording"
                  :intercept-on="interceptOn"
                  :pending-intercepts="pendingIntercepts"
                  :evidence="evidence"
                  :clear-history="clearHistory"
                  :forward-intercept="forwardIntercept"
                  :drop-intercept="dropIntercept"
                  :add-evidence="addEvidence"
                  :remove-evidence="removeEvidence"
                  @open="onSitemapOpen"
                  @toggle-recording="toggleRecording"
                  @toggle-intercept="toggleIntercept"
                />
                <FuzzerApp
                  v-else-if="win.appId === 'fuzzer'"
                  :send="sendFromFuzzer"
                  :host="hostname"
                  @open="onSitemapOpen"
                />
                <ScannerApp
                  v-else-if="win.appId === 'scanner'"
                  :host="hostname"
                  :services="services"
                  @open="onSitemapOpen"
                />
                <TerminalApp
                  v-else-if="win.appId === 'terminal'"
                  :send="sendFromTerminal"
                  :reset="reset"
                  :routes="terminalRoutes"
                  :hostname="hostname"
                />
                <ObjectivesApp
                  v-else-if="win.appId === 'objectives'"
                  :objectives="objectives"
                  :completed="completedObjectives"
                />
              </RetroWindow>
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
            @reset="onReset"
            @toggle-crt="crtOn = !crtOn"
            @about="aboutOpen = true"
          />

          <Transition name="ef-toast">
            <div
              v-if="toast"
              class="ef-desktop__toast"
              role="status"
            >
              {{ toast }}
            </div>
          </Transition>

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
        </div>
      </div>

      <div class="ef-crt__panel">
        <span class="ef-crt__brand">EFFRONT</span>
        <span
          class="ef-crt__led"
          :class="{ 'ef-crt__led--on': powered || booting }"
        />
        <button
          type="button"
          class="ef-crt__power"
          :class="{ 'ef-crt__power--pulse': !powered && !booting }"
          :aria-label="powered ? 'Desligar o laboratório' : 'Ligar o laboratório'"
          @click="togglePower"
        >
          <UIcon
            name="i-lucide-power"
            class="w-4 h-4"
          />
        </button>
      </div>
    </div>
    <div class="ef-crt__neck" />
    <div class="ef-crt__base" />
  </div>
</template>

<style scoped>
.ef-desktop {
  position: relative;
  /* Contexto de empilhamento proprio. Agora e o "quarto escuro" que segura o
     monitor CRT (moldura fixa); o desktop renderiza dentro da tela. */
  isolation: isolate;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 0;
  height: min(840px, 86vh);
  min-height: 560px;
  overflow: hidden;
  padding: 10px;
  background: radial-gradient(circle at 50% 40%, #15191d 0%, #0a0c0f 70%, #050607 100%);
  font-family: "Segoe UI", system-ui, sans-serif;
}

.ef-desktop__area {
  position: relative;
  /* Contexto de empilhamento proprio (z:0): por mais que o z de uma janela
     cresca a cada foco, ela fica contida aqui, sempre abaixo da taskbar (z:50)
     e do menu Iniciar. */
  z-index: 0;
  flex: 1;
  min-height: 0;
  overflow: hidden;
  background:
    radial-gradient(circle at 18% 12%, rgba(255, 255, 255, 0.10), transparent 45%),
    linear-gradient(145deg, #2e8f8f 0%, #176a6a 60%, #0f5555 100%);
}

.ef-desktop__area::before {
  content: "";
  position: absolute;
  inset: 0;
  pointer-events: none;
  background-image:
    linear-gradient(rgba(255, 255, 255, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255, 255, 255, 0.04) 1px, transparent 1px);
  background-size: 26px 26px;
}

.ef-desktop__icons {
  position: absolute;
  top: 12px;
  left: 12px;
  display: flex;
  flex-direction: column;
  gap: 10px;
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
  color: #eaf2f2;
  text-shadow: 0 1px 2px rgba(0, 0, 0, 0.5);
  text-align: center;
}

.ef-desktop__notice--error {
  color: #ffd4d4;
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
  z-index: 9000;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  box-shadow: 0 12px 32px rgba(0, 0, 0, 0.5);
}

.ef-desktop__about-title {
  padding: 5px 10px;
  font-size: 12px;
  font-weight: 700;
  color: #fff;
  background: linear-gradient(90deg, #1f4fd0, #4b82f5);
}

.ef-desktop__about-text {
  padding: 0 14px;
  margin-top: 10px;
  font-size: 12px;
  line-height: 1.55;
  color: #2a2f35;
}

.ef-desktop__about-close {
  margin: 14px;
  padding: 5px 16px;
  font-size: 12px;
  font-weight: 700;
  color: #22272d;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  cursor: pointer;
}

.ef-desktop__about-close:active {
  border-color: #5b626a #eef1f4 #eef1f4 #5b626a;
}

.ef-desktop__toast {
  position: absolute;
  left: 50%;
  bottom: 48px;
  transform: translateX(-50%);
  z-index: 70;
  padding: 7px 16px;
  font-size: 12px;
  font-weight: 600;
  color: #22272d;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  box-shadow: 0 6px 18px rgba(0, 0, 0, 0.4);
}

.ef-toast-enter-active,
.ef-toast-leave-active {
  transition: opacity 0.18s ease;
}

.ef-toast-enter-from,
.ef-toast-leave-to {
  opacity: 0;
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

/* Moldura (plastico bege com bisel) fixa: casca permanente do monitor. Preenche
   o box: cresce em altura e ocupa quase toda a largura. */
.ef-crt {
  width: min(98%, 1240px);
  flex: 1 1 auto;
  min-height: 0;
  display: flex;
  flex-direction: column;
  padding: 16px 16px 0;
  background: #cdc6b3;
  border-radius: 16px 16px 10px 10px;
  border: 2px solid #b4ac95;
  box-shadow:
    inset 4px 4px 0 0 #ece8da,
    inset -5px -5px 0 0 #918973,
    0 18px 40px rgba(0, 0, 0, 0.55);
}

/* Tela do monitor: moldura escura do tubo. O conteudo (standby ou desktop) vive
   dentro dela. */
.ef-crt__screen {
  position: relative;
  flex: 1 1 auto;
  min-height: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 10px;
  border-radius: 10px;
  background:
    radial-gradient(ellipse at 50% 45%, #0c1512 0%, #060a08 70%, #030504 100%);
  box-shadow:
    inset 0 0 0 8px #1c1a15,
    inset 0 0 36px rgba(0, 0, 0, 0.9);
  overflow: hidden;
}

/* Desktop dentro da tela: preenche toda a area util. */
.ef-crt__inner {
  position: relative;
  align-self: stretch;
  width: 100%;
  min-height: 0;
  display: flex;
  flex-direction: column;
  border-radius: 4px;
  overflow: hidden;
}

/* Standby/boot: centralizado, com as linhas de varredura CRT (so quando off). */
.ef-crt__standby-wrap {
  position: relative;
  align-self: stretch;
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.ef-crt__standby-wrap::after {
  content: "";
  position: absolute;
  inset: 0;
  pointer-events: none;
  background: repeating-linear-gradient(
    to bottom,
    rgba(0, 0, 0, 0.16) 0,
    rgba(0, 0, 0, 0.16) 1px,
    transparent 2px,
    transparent 3px
  );
}

.ef-crt__screen--booting {
  animation: ef-crt-flicker 0.9s steps(2) 1;
}

.ef-crt__standby {
  font-family: "Courier New", monospace;
  font-size: 15px;
  letter-spacing: 0.05em;
  color: #3a5247;
}

.ef-crt__boot {
  display: flex;
  flex-direction: column;
  gap: 5px;
  font-family: "Courier New", monospace;
  font-size: 15px;
  color: #7ff0ae;
  text-shadow: 0 0 6px rgba(34, 197, 94, 0.55);
}

.ef-crt__boot-line--dim {
  color: #3f7a5c;
}

/* Faixa inferior da moldura: marca + LED + botao de power */
.ef-crt__panel {
  display: flex;
  align-items: center;
  gap: 12px;
  height: 46px;
  padding: 0 6px;
}

.ef-crt__brand {
  font-family: "Courier New", monospace;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.22em;
  color: #6f6752;
}

.ef-crt__led {
  width: 9px;
  height: 9px;
  margin-left: auto;
  border-radius: 50%;
  background: #ff4040;
  box-shadow: 0 0 6px rgba(255, 64, 64, 0.8), inset 0 0 2px #ffd0d0;
}

.ef-crt__led--on {
  background: #22ff6a;
  box-shadow: 0 0 8px rgba(34, 255, 106, 0.9), inset 0 0 2px #d0ffd8;
}

.ef-crt__power {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 40px;
  height: 26px;
  color: #4a443a;
  background: #cdc6b3;
  border: none;
  box-shadow:
    inset 3px 3px 0 0 #ece8da,
    inset -3px -3px 0 0 #918973,
    0 0 0 2px #3d3a33;
  cursor: pointer;
  transition: transform 0.1s ease;
}

.ef-crt__power:hover {
  color: #1f8a5a;
}

.ef-crt__power:active {
  box-shadow:
    inset -3px -3px 0 0 #ece8da,
    inset 3px 3px 0 0 #807b70,
    0 0 0 2px #3d3a33;
}

.ef-crt__power:focus-visible {
  outline: 2px solid #22ff6a;
  outline-offset: 3px;
}

.ef-crt__power--pulse {
  animation: ef-power-pulse 2s ease-in-out infinite;
}

/* Pescoco + base do monitor */
.ef-crt__neck {
  width: 90px;
  height: 20px;
  background: #b4ac95;
  border-left: 2px solid #918973;
  border-right: 2px solid #918973;
}

.ef-crt__base {
  width: clamp(160px, 32%, 240px);
  height: 16px;
  background: #cdc6b3;
  border-radius: 4px 4px 8px 8px;
  box-shadow:
    inset 3px 3px 0 0 #ece8da,
    inset -4px -4px 0 0 #918973,
    0 10px 20px rgba(0, 0, 0, 0.5);
}

@keyframes ef-power-pulse {
  0%, 100% { color: #4a443a; }
  50% { color: #1f8a5a; }
}

@keyframes ef-crt-flicker {
  0% { opacity: 1; }
  45% { opacity: 0.8; }
  50% { opacity: 0.3; }
  55% { opacity: 0.9; }
  100% { opacity: 1; }
}

@media (prefers-reduced-motion: reduce) {
  .ef-crt__power--pulse,
  .ef-crt__screen--booting {
    animation: none;
  }
}
</style>
