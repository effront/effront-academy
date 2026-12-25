<script setup lang="ts">
// RealLabDesktop - casca de "mini PC" retro para o LAB REAL (container + rede
// isolada), irma do RetroDesktop (que serve o WebLab simulado). Reusa o window
// manager e os componentes de janela/taskbar/icone; troca o motor declarativo
// pelo ciclo de vida real (useLabSession) e os apps simulados por: Terminal real
// (xterm via proxy do Nitro), Alvo & Status, Objetivos e Dicas.
//
// Visual inspirado no projeto my-personal-computer de Stefani Marchi
// (stefani16bit), licenca MIT. CSS retro proprio, escopado a este componente.
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useWindowManager, type DesktopWindow } from '~/composables/useWindowManager'
import { useLabSession } from '~/composables/useLabSession'
import { useAuth } from '~/composables/useAuth'
import type { DesktopAppMeta } from './catalog'

interface LabFrontMatter {
  lab?: boolean
  checklist?: string[]
  hints?: string[]
}

const props = defineProps<{
  lessonHashid: string
  labType?: string
  frontMatter?: LabFrontMatter
}>()

const lab = useLabSession({ lessonHashid: props.lessonHashid, labType: props.labType })
const { user } = useAuth()

const REAL_LAB_APPS: DesktopAppMeta[] = [
  { id: 'terminal', title: 'Terminal', icon: 'i-lucide-terminal', iconImg: '/weblab/icons/terminal.png', w: 700, h: 440 },
  { id: 'objectives', title: 'Objetivos', icon: 'i-lucide-target', iconImg: '/weblab/icons/objetivos.png', w: 380, h: 440 }
]

const catalog = new Map(REAL_LAB_APPS.map(app => [app.id, { title: app.title, w: app.w, h: app.h }]))
const storageKey = `effront-reallab-desktop-${props.lessonHashid}`
const wm = useWindowManager(storageKey, catalog)

const checklist = computed<string[]>(() => props.frontMatter?.checklist ?? [])
const hints = computed<string[]>(() => props.frontMatter?.hints ?? [])

const areaRef = ref<HTMLElement | null>(null)
const bounds = ref({ w: 960, h: 560 })
const crtOn = ref(false)
const aboutOpen = ref(false)
const confirmStop = ref(false)
// Monitor comeca DESLIGADO (como no WebLab). Ligar mostra o login do Timer Cafe;
// so depois de "Conectar" (entered) o aluno entra no desktop. As infos do lab
// carregam em segundo plano (lab.init) enquanto o monitor esta off, entao nao ha
// atraso ao entrar.
const powered = ref(false)
const booting = ref(false)
const entered = ref(false)
const toast = ref('')
let toastTimer: ReturnType<typeof setTimeout> | null = null
let bootTimer: ReturnType<typeof setTimeout> | null = null

type Screen = 'off' | 'bootanim' | 'login' | 'novpn' | 'connecting' | 'desktop' | 'expired' | 'failed'

const screen = computed<Screen>(() => {
  if (!powered.value && !booting.value) return 'off'
  if (booting.value) return 'bootanim'
  if (!entered.value) return 'login'
  if (!lab.vpnConfig.value) return 'novpn'
  if (lab.loading.value) return 'connecting'
  const st = lab.status.value
  if (st === 'running') return 'desktop'
  if (st === 'expired') return 'expired'
  if (st === 'failed' || st === 'terminated') return 'failed'
  return 'connecting'
})

const screenOn = computed(() => powered.value || booting.value)

// Credencial nostalgica pre-preenchida (so casca): nick do aluno, servico = lab,
// numero da estacao derivado do 3o octeto do IP-alvo (ex.: 10.13.3.10 -> 03).
const nick = computed(() => user.value?.username || user.value?.name || 'aluno')
const service = computed(() => props.labType ?? 'LABORATÓRIO')
const station = computed(() => {
  const ip = lab.session.value?.target_ip
  const octet = ip ? ip.split('.')[2] : undefined
  const n = octet ? Number(octet) : NaN
  return Number.isFinite(n) ? String(n).padStart(2, '0') : '01'
})

function flashToast(message: string): void {
  toast.value = message
  if (toastTimer) clearTimeout(toastTimer)
  toastTimer = setTimeout(() => {
    toast.value = ''
  }, 1800)
}

function powerOn(): void {
  if (powered.value || booting.value) return
  // Se o lab ja esta de pe e o aluno ja tinha entrado, religar o monitor volta
  // direto pro desktop, sem reprisar a BIOS nem o login.
  if (entered.value && lab.status.value === 'running') {
    powered.value = true
    return
  }
  booting.value = true
  bootTimer = setTimeout(() => {
    booting.value = false
    powered.value = true
  }, 900)
}

function onPower(): void {
  if (!powered.value && !booting.value) {
    powerOn()
    return
  }
  // Desligar o monitor e so standby: nao destroi a sessao nem perde o estado do
  // desktop (janelas, login). Religar cai direto onde parou se o lab segue de pe.
  powered.value = false
}

// "Conectar" no login do Timer Cafe: entra no desktop; se nao houver sessao
// rodando, inicia o lab (o estado 'connecting' cobre o provisionamento).
function onConnect(): void {
  if (!lab.vpnConfig.value) return
  entered.value = true
  const st = lab.status.value
  if (st === 'running' || lab.loading.value) return
  lab.resetSession()
  void lab.startLab()
}

function measure(): void {
  const el = areaRef.value
  if (!el) return
  bounds.value = { w: el.clientWidth, h: el.clientHeight }
  fitWindows()
}

// Mantem toda janela dentro da area visivel (ver RetroDesktop). So mexe no que
// precisa, nunca nas maximizadas.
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

function bootDefaults(): void {
  measure()
  wm.restore()
  // Abre o Terminal so se ainda nao houver um; assim religar o monitor ou reentrar
  // no desktop nao empilha varios terminais. Objetivos/Dicas o aluno abre pelos
  // icones ou pelo menu Iniciar.
  if (!wm.windows.value.some(w => w.appId === 'terminal')) {
    wm.open('terminal')
  }
  fitWindows()
}

// "Reiniciar lab" na taskbar reconecta o terminal (fecha e reabre a janela, o que
// recria o WebSocket) sem destruir a sessao do container.
function reconnectTerminal(): void {
  const term = wm.windows.value.find(w => w.appId === 'terminal')
  if (term) wm.close(term.id)
  void nextTick(() => {
    wm.open('terminal')
    flashToast('Terminal reconectado')
  })
}

// Quando o terminal cai (fechou ou deu erro), confere no servidor se a sessao morreu,
// para a UI sair do estado "rodando" pendurado e mostrar a tela de reconectar.
function onTerminalState(s: 'connecting' | 'open' | 'closed' | 'error'): void {
  if (s === 'closed' || s === 'error') void lab.revalidate()
}

function onStop(): void {
  void lab.stopLab().then(() => {
    wm.closeAll()
    entered.value = false
  })
}

function doStop(): void {
  confirmStop.value = false
  onStop()
}

function onAboutKeydown(e: KeyboardEvent): void {
  if (e.key === 'Escape' && aboutOpen.value) aboutOpen.value = false
}

watch(() => screen.value, (s) => {
  if (s === 'desktop') void nextTick(bootDefaults)
})

onMounted(() => {
  void lab.init()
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
    <div class="ef-crt">
      <div
        class="ef-crt__screen"
        :class="{ 'ef-crt__screen--off': !screenOn, 'ef-crt__screen--booting': screen === 'bootanim' }"
      >
        <!-- Desligado: standby, clique no power -->
        <div
          v-if="screen === 'off'"
          class="ef-crt__standby-wrap"
        >
          <p class="ef-crt__standby">
            Clique no botão de power para ligar o laboratório
          </p>
        </div>

        <!-- Ligando: animacao curta de boot -->
        <div
          v-else-if="screen === 'bootanim'"
          class="ef-crt__standby-wrap"
        >
          <div class="ef-crt__boot">
            <p class="ef-crt__boot-line">
              Effront LabNet BIOS v1.0
            </p>
            <p class="ef-crt__boot-line ef-crt__boot-line--dim">
              Inicializando terminal...
            </p>
          </div>
        </div>

        <!-- Ligado + nao conectado: login do Timer Cafe -->
        <div
          v-else-if="screen === 'login'"
          class="ef-crt__inner"
        >
          <LabCafeLogin
            :service="service"
            :nick="nick"
            :station="station"
            :vpn-ok="!!lab.vpnConfig.value"
            @connect="onConnect"
          />
        </div>

        <!-- Conectando: provisionando o container -->
        <div
          v-else-if="screen === 'connecting'"
          class="ef-crt__inner ef-connect"
        >
          <p class="ef-connect__title">
            Conectando ao terminal...
          </p>
          <p class="ef-connect__msg">
            {{ lab.provisionMessage.value }}
          </p>
          <div class="ef-connect__bar">
            <div
              class="ef-connect__fill"
              :style="{ width: `${lab.provisionProgress.value}%` }"
            />
          </div>
          <p class="ef-connect__pct">
            {{ lab.provisionProgress.value }}%
          </p>
        </div>

        <!-- Expirado / falhou -->
        <div
          v-else-if="screen === 'expired' || screen === 'failed'"
          class="ef-crt__msg-wrap"
        >
          <div class="ef-crt__msg">
            <p class="ef-crt__msg-title">
              {{ screen === 'expired' ? 'Sessão expirada' : 'Falha ao conectar' }}
            </p>
            <p class="ef-crt__msg-text">
              {{ screen === 'expired' ? 'O tempo da sessão acabou.' : 'Não foi possível iniciar o ambiente.' }}
            </p>
            <button
              type="button"
              class="ef-crt__msg-link"
              @click="onConnect"
            >
              Tentar novamente
            </button>
          </div>
        </div>

        <!-- Conectado: o desktop dentro da tela -->
        <div
          v-else
          class="ef-crt__inner"
        >
          <div
            ref="areaRef"
            class="ef-desktop__area"
          >
            <ul class="ef-desktop__icons">
              <li
                v-for="app in REAL_LAB_APPS"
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
              <RealTerminalApp
                v-if="win.appId === 'terminal'"
                :ws-path="lab.terminalWsPath.value"
                @state="onTerminalState"
              />
              <LabChecklistApp
                v-else-if="win.appId === 'objectives'"
                :items="checklist"
              />
            </RetroWindow>
          </div>

          <!-- HUD do Timer Cafe: fora da area de janelas, sempre no topo. -->
          <div class="ef-desktop__cafebar">
            <LabCafeBar
              :timer-display="lab.timerDisplay.value"
              :station="station"
              :target-ip="lab.session.value?.target_ip ?? ''"
              :copied="lab.copied.value"
              :extendable="lab.session.value?.extendable ?? false"
              @extend="lab.extendLab"
              @stop="confirmStop = true"
              @copy="lab.copyIp"
            />
          </div>

          <!-- Clippy: dicas no canto inferior esquerdo, acima da taskbar. -->
          <div class="ef-desktop__clippy">
            <LabClippy :hints="hints" />
          </div>

          <RetroTaskbar
            :windows="wm.windows.value"
            :apps="REAL_LAB_APPS"
            :crt-on="crtOn"
            :active-id="activeId"
            @open="wm.open($event)"
            @focus-window="wm.focus($event)"
            @reset="reconnectTerminal"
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
            aria-label="Sobre o laboratório"
          >
            <p class="ef-desktop__about-title">
              Laboratório real - desktop
            </p>
            <p class="ef-desktop__about-text">
              Um mini ambiente de desktop por cima do laboratório real da Effront
              Academy. O Terminal é um shell de verdade dentro da máquina atacante,
              na mesma rede isolada que a máquina-alvo.
            </p>
            <button
              type="button"
              class="ef-desktop__about-close"
              @click="aboutOpen = false"
            >
              Fechar
            </button>
          </div>

          <!-- Confirmacao de encerrar -->
          <div
            v-if="confirmStop"
            class="ef-desktop__about-backdrop"
            @click="confirmStop = false"
          />
          <div
            v-if="confirmStop"
            class="ef-desktop__about"
            role="dialog"
            aria-modal="true"
            aria-label="Encerrar laboratório"
          >
            <p class="ef-desktop__about-title">
              Encerrar laboratório
            </p>
            <p class="ef-desktop__about-text">
              Tem certeza? A máquina-alvo e o terminal serão desligados e o
              progresso não salvo será perdido.
            </p>
            <div class="ef-desktop__confirm-actions">
              <button
                type="button"
                class="ef-desktop__about-close"
                @click="confirmStop = false"
              >
                Cancelar
              </button>
              <button
                type="button"
                class="ef-desktop__about-close ef-desktop__about-close--danger"
                @click="doStop"
              >
                Encerrar
              </button>
            </div>
          </div>

          <!-- Overlay enquanto encerra (o teardown do container leva alguns segundos) -->
          <div
            v-if="lab.stopping.value"
            class="ef-desktop__stopping"
          >
            <UIcon
              name="i-lucide-loader-2"
              class="w-6 h-6 ef-desktop__stopping-spin"
            />
            <p>Encerrando sessão...</p>
          </div>
        </div>
      </div>

      <div class="ef-crt__panel">
        <span class="ef-crt__brand">EFFRONT</span>
        <span
          class="ef-crt__led"
          :class="{ 'ef-crt__led--on': screenOn }"
        />
        <button
          type="button"
          class="ef-crt__power"
          :class="{ 'ef-crt__power--pulse': screen === 'off' }"
          :aria-label="screenOn ? 'Desligar o monitor' : 'Ligar o laboratório'"
          @click="onPower"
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
/* Casca CRT: espelha a do RetroDesktop (mesmas classes .ef-*, escopadas por
   componente, sem colisao). Mantida separada de proposito: o lab real e o WebLab
   simulado evoluem independentes, e nada do motor simulado vaza pra ca. */
.ef-desktop {
  position: relative;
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

.ef-desktop__cafebar {
  position: absolute;
  top: 10px;
  right: 10px;
  z-index: 2;
}

.ef-desktop__clippy {
  position: absolute;
  left: 12px;
  bottom: 44px;
  z-index: 3;
}

/* Tela "Conectando": provisionamento do container, no mesmo azul do login café. */
.ef-connect {
  align-items: center;
  justify-content: center;
  gap: 10px;
  padding: 24px;
  background: linear-gradient(180deg, #aebfe6 0%, #8ea4d8 45%, #7f98d2 100%);
  font-family: "Tahoma", "Segoe UI", system-ui, sans-serif;
  color: #16305f;
}

.ef-connect__title {
  font-size: 15px;
  font-weight: 800;
  font-style: italic;
  color: #1f3f7f;
}

.ef-connect__msg {
  font-size: 12px;
  color: #2b4f8f;
}

.ef-connect__bar {
  width: min(320px, 70%);
  height: 10px;
  border-radius: 5px;
  background: rgba(255, 255, 255, 0.5);
  border: 1px solid #6b84bd;
  overflow: hidden;
}

.ef-connect__fill {
  height: 100%;
  background: linear-gradient(180deg, #4b82f5, #2b5fc0);
  transition: width 0.5s ease;
}

.ef-connect__pct {
  font-family: "Courier New", monospace;
  font-size: 11px;
  color: #2b4f8f;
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

.ef-desktop__confirm-actions {
  display: flex;
  gap: 8px;
  margin: 14px;
}

.ef-desktop__about-close--danger {
  color: #fff;
  background: #c0392b;
  border-color: #e88 #7a1f16 #7a1f16 #e88;
}

.ef-desktop__stopping {
  position: absolute;
  inset: 0;
  z-index: 9100;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  background: rgba(3, 5, 4, 0.82);
  color: #cfe9dc;
  font-family: "Courier New", monospace;
  font-size: 13px;
}

.ef-desktop__stopping-spin {
  animation: ef-spin 0.9s linear infinite;
}

@keyframes ef-spin {
  to { transform: rotate(360deg); }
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

.ef-crt__standby-wrap,
.ef-crt__msg-wrap {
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
  text-align: center;
  padding: 0 20px;
}

.ef-crt__boot {
  display: flex;
  flex-direction: column;
  gap: 8px;
  width: min(360px, 80%);
  font-family: "Courier New", monospace;
  font-size: 15px;
  color: #7ff0ae;
  text-shadow: 0 0 6px rgba(34, 197, 94, 0.55);
}

.ef-crt__boot-line--dim {
  color: #3f7a5c;
  font-size: 13px;
}

.ef-crt__boot-bar {
  margin-top: 6px;
  height: 8px;
  border-radius: 4px;
  background: rgba(127, 240, 174, 0.12);
  overflow: hidden;
}

.ef-crt__boot-fill {
  height: 100%;
  border-radius: 4px;
  background: #22c55e;
  box-shadow: 0 0 8px rgba(34, 197, 94, 0.7);
  transition: width 0.5s ease;
}

.ef-crt__msg {
  max-width: 320px;
  padding: 0 20px;
  text-align: center;
  font-family: "Courier New", monospace;
  color: #cfe9dc;
}

.ef-crt__msg-title {
  font-size: 16px;
  font-weight: 700;
  color: #7ff0ae;
  margin-bottom: 8px;
}

.ef-crt__msg-text {
  font-size: 13px;
  line-height: 1.5;
  color: #6f9586;
}

.ef-crt__msg-link {
  display: inline-block;
  margin-top: 14px;
  padding: 7px 16px;
  font-size: 12px;
  font-weight: 700;
  color: #0c1512;
  background: #34d399;
  border-radius: 6px;
  text-decoration: none;
}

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
