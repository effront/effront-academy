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
          <img
            v-if="app.iconImg"
            :src="app.iconImg"
            :alt="app.title"
            class="w-4 h-4 object-contain"
            draggable="false"
          >
          <UIcon
            v-else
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
            name="i-lucide-monitor"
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
  position: relative;
  z-index: 50;
  display: flex;
  align-items: center;
  gap: 6px;
  height: 36px;
  padding: 3px 6px;
  background: #c3cad1;
  border-top: 2px solid #eef1f4;
}

.ef-start {
  position: relative;
}

.ef-start__btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 28px;
  padding: 0 12px 0 10px;
  font-size: 13px;
  font-weight: 700;
  color: #1c2127;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  cursor: pointer;
}

.ef-start__btn :deep(svg) {
  color: #1f9d6b;
}

.ef-start__btn--on,
.ef-start__btn:active {
  border-color: #5b626a #eef1f4 #eef1f4 #5b626a;
}

.ef-menu {
  position: absolute;
  bottom: 34px;
  left: 0;
  z-index: 60;
  width: 200px;
  padding: 3px;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  box-shadow: 0 -6px 22px rgba(0, 0, 0, 0.4);
}

.ef-menu__title {
  padding: 6px 10px 8px;
  font-size: 12px;
  font-weight: 700;
  color: #fff;
  background: linear-gradient(90deg, #1f4fd0, #4b82f5);
  margin-bottom: 3px;
}

.ef-menu__item {
  display: flex;
  align-items: center;
  gap: 9px;
  width: 100%;
  padding: 7px 10px;
  font-size: 12px;
  color: #22272d;
  background: transparent;
  border: none;
  cursor: pointer;
  text-align: left;
}

.ef-menu__item:hover,
.ef-menu__item:focus-visible {
  background: #1f4fd0;
  color: #fff;
  outline: none;
}

.ef-menu__sep {
  height: 2px;
  margin: 3px 2px;
  border-top: 1px solid #8d949c;
  border-bottom: 1px solid #eef1f4;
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
  font-size: 12px;
  color: #22272d;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  cursor: pointer;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.ef-task--active {
  color: #11151a;
  background: #aab2b9;
  border-color: #5b626a #eef1f4 #eef1f4 #5b626a;
}

.ef-clock {
  padding: 0 10px;
  font-size: 12px;
  color: #22272d;
  background: #b4bbc2;
  border: 2px solid;
  border-color: #5b626a #eef1f4 #eef1f4 #5b626a;
  line-height: 26px;
}
</style>
