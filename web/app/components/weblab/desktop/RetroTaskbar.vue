<script setup lang="ts">
// Taskbar retro: botao Iniciar + menu (apps, reiniciar lab, toggle CRT, Sobre),
// botoes das janelas abertas (clique foca/restaura) e relogio ao vivo.
import { onBeforeUnmount, onMounted, ref } from 'vue'
import type { DesktopWindow } from '~/composables/useWindowManager'
import type { DesktopAppMeta } from './catalog'

const props = defineProps<{
  windows: DesktopWindow[]
  apps: DesktopAppMeta[]
  crtOn: boolean
  activeId: string | null
}>()

const emit = defineEmits<{
  open: [appId: string]
  focusWindow: [id: string]
  reset: []
  toggleCrt: []
  about: []
}>()

const menuOpen = ref(false)
const clock = ref('--:--:--')
const startRef = ref<HTMLElement | null>(null)
let timer: ReturnType<typeof setInterval> | null = null

function tick(): void {
  clock.value = new Date().toLocaleTimeString('pt-BR', { hour12: false })
}

function toggleMenu(): void {
  menuOpen.value = !menuOpen.value
}

function closeMenu(): void {
  menuOpen.value = false
}

function openApp(appId: string): void {
  emit('open', appId)
  closeMenu()
}

function doReset(): void {
  emit('reset')
  closeMenu()
}

function doToggleCrt(): void {
  emit('toggleCrt')
  closeMenu()
}

function doAbout(): void {
  emit('about')
  closeMenu()
}

function isActive(win: DesktopWindow): boolean {
  return win.id === props.activeId && !win.minimized
}

// Fecha o menu Iniciar ao clicar fora dele ou apertar Esc.
function onDocPointerDown(e: PointerEvent): void {
  if (!menuOpen.value) return
  const root = startRef.value
  if (root && e.target instanceof Node && !root.contains(e.target)) closeMenu()
}

function onKeydown(e: KeyboardEvent): void {
  if (e.key === 'Escape' && menuOpen.value) closeMenu()
}

onMounted(() => {
  tick()
  timer = setInterval(tick, 1000)
  document.addEventListener('pointerdown', onDocPointerDown)
  window.addEventListener('keydown', onKeydown)
})

onBeforeUnmount(() => {
  if (timer) clearInterval(timer)
  document.removeEventListener('pointerdown', onDocPointerDown)
  window.removeEventListener('keydown', onKeydown)
})
</script>

<template>
  <div class="ef-taskbar">
    <div
      ref="startRef"
      class="ef-start"
    >
      <button
        type="button"
        class="ef-start__btn"
        :class="{ 'ef-start__btn--on': menuOpen }"
        aria-haspopup="menu"
        aria-controls="ef-start-menu"
        :aria-expanded="menuOpen"
        @click="toggleMenu"
      >
        <UIcon
          name="i-lucide-terminal"
          class="w-4 h-4"
        />
        <span>Iniciar</span>
      </button>

      <div
        v-if="menuOpen"
        id="ef-start-menu"
        class="ef-menu"
        role="menu"
      >
        <p class="ef-menu__title">
          WebLab
        </p>
        <button
          v-for="app in apps"
          :key="app.id"
          type="button"
          class="ef-menu__item"
          role="menuitem"
          @click="openApp(app.id)"
        >
          <UIcon
            :name="app.icon"
            class="w-4 h-4"
          />
          <span>{{ app.title }}</span>
        </button>
        <div class="ef-menu__sep" />
        <button
          type="button"
          class="ef-menu__item"
          role="menuitem"
          @click="doToggleCrt"
        >
          <UIcon
            name="i-lucide-scan-line"
            class="w-4 h-4"
          />
          <span>{{ crtOn ? 'Desligar CRT' : 'Ligar CRT' }}</span>
        </button>
        <button
          type="button"
          class="ef-menu__item"
          role="menuitem"
          @click="doReset"
        >
          <UIcon
            name="i-lucide-rotate-ccw"
            class="w-4 h-4"
          />
          <span>Reiniciar lab</span>
        </button>
        <button
          type="button"
          class="ef-menu__item"
          role="menuitem"
          @click="doAbout"
        >
          <UIcon
            name="i-lucide-info"
            class="w-4 h-4"
          />
          <span>Sobre</span>
        </button>
      </div>
    </div>

    <div class="ef-tasks">
      <button
        v-for="win in windows"
        :key="win.id"
        type="button"
        class="ef-task"
        :class="{ 'ef-task--active': isActive(win) }"
        @click="emit('focusWindow', win.id)"
      >
        {{ win.title }}
      </button>
    </div>

    <div
      class="ef-clock"
      aria-label="Relógio"
    >
      {{ clock }}
    </div>
  </div>
</template>

<style scoped>
.ef-taskbar {
  display: flex;
  align-items: center;
  gap: 6px;
  height: 36px;
  padding: 3px 6px;
  background: #16241d;
  border-top: 2px solid #4f7a66;
}

.ef-start {
  position: relative;
}

.ef-start__btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 28px;
  padding: 0 10px;
  font-family: "Courier New", monospace;
  font-size: 13px;
  font-weight: 700;
  color: #e9fff4;
  background: #0f6b45;
  border: 2px solid;
  border-color: #58d39c #06351f #06351f #58d39c;
  cursor: pointer;
}

.ef-start__btn--on,
.ef-start__btn:active {
  border-color: #06351f #58d39c #58d39c #06351f;
}

.ef-menu {
  position: absolute;
  bottom: 34px;
  left: 0;
  width: 190px;
  padding: 6px;
  background: #11201a;
  border: 2px solid;
  border-color: #4f7a66 #07100c #07100c #4f7a66;
  box-shadow: 0 -8px 24px rgba(0, 0, 0, 0.5);
}

.ef-menu__title {
  padding: 4px 8px 8px;
  font-family: "Courier New", monospace;
  font-size: 12px;
  font-weight: 700;
  color: #58d39c;
  border-bottom: 1px solid #284438;
  margin-bottom: 4px;
}

.ef-menu__item {
  display: flex;
  align-items: center;
  gap: 8px;
  width: 100%;
  padding: 6px 8px;
  font-size: 12px;
  color: #d4ece0;
  background: transparent;
  border: none;
  cursor: pointer;
  text-align: left;
}

.ef-menu__item:hover,
.ef-menu__item:focus-visible {
  background: #0f6b45;
  color: #e9fff4;
  outline: none;
}

.ef-menu__sep {
  height: 1px;
  margin: 4px 0;
  background: #284438;
}

.ef-tasks {
  display: flex;
  align-items: center;
  gap: 4px;
  flex: 1;
  min-width: 0;
  overflow-x: auto;
}

.ef-task {
  max-width: 160px;
  height: 28px;
  padding: 0 10px;
  font-family: "Courier New", monospace;
  font-size: 12px;
  color: #cfe6da;
  background: #0d1f17;
  border: 2px solid;
  border-color: #3b5b4d #0a130f #0a130f #3b5b4d;
  cursor: pointer;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.ef-task--active {
  color: #e9fff4;
  background: #16342699;
  border-color: #0a130f #3b5b4d #3b5b4d #0a130f;
}

.ef-clock {
  padding: 0 10px;
  font-family: "Courier New", monospace;
  font-size: 12px;
  color: #8be6b6;
  background: #0d1f17;
  border: 2px solid;
  border-color: #0a130f #3b5b4d #3b5b4d #0a130f;
  line-height: 26px;
}
</style>
