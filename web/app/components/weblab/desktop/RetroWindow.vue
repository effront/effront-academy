<script setup lang="ts">
// Janela generica do desktop retro. Arrastavel (pointer events na barra, sem
// libs externas), redimensionavel pelo canto, presa aos limites do desktop e
// sobe de z no foco. Acessivel: role="dialog", aria-label, foco ao abrir, Esc
// fecha, botoes reais. O conteudo (app) vem pelo slot.
import { computed, onMounted, ref } from 'vue'
import type { DesktopWindow } from '~/composables/useWindowManager'

const props = defineProps<{
  win: DesktopWindow
  active: boolean
  bounds: { w: number, h: number }
}>()

const emit = defineEmits<{
  focus: []
  close: []
  minimize: []
  maximize: []
  move: [x: number, y: number]
  moveend: []
  resize: [w: number, h: number]
  resizeend: []
}>()

const MIN_W = 260
const MIN_H = 180

const winRef = ref<HTMLElement | null>(null)

function clamp(value: number, min: number, max: number): number {
  if (max < min) return min
  return Math.min(Math.max(value, min), max)
}

interface DragState { px: number, py: number, base: number, secondary: number }
let drag: DragState | null = null
let resizing: DragState | null = null

function onDragMove(event: PointerEvent): void {
  if (!drag) return
  const maxX = Math.max(0, props.bounds.w - props.win.w)
  const maxY = Math.max(0, props.bounds.h - props.win.h)
  const nx = clamp(drag.base + (event.clientX - drag.px), 0, maxX)
  const ny = clamp(drag.secondary + (event.clientY - drag.py), 0, maxY)
  emit('move', nx, ny)
}

function endDrag(): void {
  drag = null
  window.removeEventListener('pointermove', onDragMove)
  window.removeEventListener('pointerup', endDrag)
  emit('moveend')
}

function startDrag(event: PointerEvent): void {
  if (props.win.maximized) return
  emit('focus')
  drag = { px: event.clientX, py: event.clientY, base: props.win.x, secondary: props.win.y }
  window.addEventListener('pointermove', onDragMove)
  window.addEventListener('pointerup', endDrag)
}

function onResizeMove(event: PointerEvent): void {
  if (!resizing) return
  const maxW = Math.max(MIN_W, props.bounds.w - props.win.x)
  const maxH = Math.max(MIN_H, props.bounds.h - props.win.y)
  const nw = clamp(resizing.base + (event.clientX - resizing.px), MIN_W, maxW)
  const nh = clamp(resizing.secondary + (event.clientY - resizing.py), MIN_H, maxH)
  emit('resize', nw, nh)
}

function endResize(): void {
  resizing = null
  window.removeEventListener('pointermove', onResizeMove)
  window.removeEventListener('pointerup', endResize)
  emit('resizeend')
}

function startResize(event: PointerEvent): void {
  if (props.win.maximized) return
  event.stopPropagation()
  emit('focus')
  resizing = { px: event.clientX, py: event.clientY, base: props.win.w, secondary: props.win.h }
  window.addEventListener('pointermove', onResizeMove)
  window.addEventListener('pointerup', endResize)
}

const style = computed(() => {
  if (props.win.maximized) {
    return { inset: '0', width: '100%', height: '100%', zIndex: String(props.win.z) }
  }
  return {
    left: `${props.win.x}px`,
    top: `${props.win.y}px`,
    width: `${props.win.w}px`,
    height: `${props.win.h}px`,
    zIndex: String(props.win.z)
  }
})

onMounted(() => {
  winRef.value?.focus()
})
</script>

<template>
  <div
    ref="winRef"
    class="ef-win"
    :class="{ 'ef-win--active': active }"
    :style="style"
    role="dialog"
    :aria-label="win.title"
    tabindex="-1"
    @pointerdown="emit('focus')"
    @keydown.esc="emit('close')"
  >
    <div
      class="ef-win__bar"
      @pointerdown="startDrag"
      @dblclick="emit('maximize')"
    >
      <span class="ef-win__title">{{ win.title }}</span>
      <div class="ef-win__btns">
        <button
          type="button"
          class="ef-win__btn"
          aria-label="Minimizar janela"
          @pointerdown.stop
          @click="emit('minimize')"
        >
          <span aria-hidden="true">_</span>
        </button>
        <button
          type="button"
          class="ef-win__btn"
          :aria-label="win.maximized ? 'Restaurar janela' : 'Maximizar janela'"
          @pointerdown.stop
          @click="emit('maximize')"
        >
          <span aria-hidden="true">{{ win.maximized ? '❐' : '□' }}</span>
        </button>
        <button
          type="button"
          class="ef-win__btn ef-win__btn--close"
          aria-label="Fechar janela"
          @pointerdown.stop
          @click="emit('close')"
        >
          <span aria-hidden="true">×</span>
        </button>
      </div>
    </div>

    <div class="ef-win__body">
      <slot />
    </div>

    <div
      v-if="!win.maximized"
      class="ef-win__resize"
      aria-hidden="true"
      @pointerdown="startResize"
    />
  </div>
</template>

<style scoped>
.ef-win {
  position: absolute;
  display: flex;
  flex-direction: column;
  min-width: 260px;
  min-height: 180px;
  background: #c3cad1;
  border: 2px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  box-shadow: 0 10px 28px rgba(0, 0, 0, 0.45);
  outline: none;
  overflow: hidden;
}

.ef-win__bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  height: 26px;
  margin: 2px;
  padding: 0 4px 0 8px;
  cursor: grab;
  user-select: none;
  background: linear-gradient(90deg, #8d969e, #aab2b9);
  color: #eef1f5;
  touch-action: none;
}

.ef-win--active .ef-win__bar {
  background: linear-gradient(90deg, #1f4fd0, #4b82f5);
  color: #ffffff;
}

.ef-win__bar:active {
  cursor: grabbing;
}

.ef-win__title {
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.01em;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.ef-win__btns {
  display: flex;
  align-items: center;
  gap: 3px;
}

.ef-win__btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 18px;
  height: 18px;
  padding: 0;
  font-size: 12px;
  line-height: 1;
  color: #22272d;
  background: #c3cad1;
  border: 1px solid;
  border-color: #eef1f4 #5b626a #5b626a #eef1f4;
  cursor: pointer;
}

.ef-win__btn:active {
  border-color: #5b626a #eef1f4 #eef1f4 #5b626a;
}

.ef-win__btn--close:hover {
  background: #e86b6b;
  color: #fff;
}

.ef-win__body {
  flex: 1;
  min-height: 0;
  overflow: auto;
  margin: 0 2px 2px;
  background: #121821;
  color: #d6dbe2;
  border: 1px solid;
  border-color: #5b626a #eef1f4 #eef1f4 #5b626a;
  padding: 10px;
}

.ef-win__resize {
  position: absolute;
  right: 0;
  bottom: 0;
  width: 16px;
  height: 16px;
  cursor: nwse-resize;
  touch-action: none;
  background: repeating-linear-gradient(
    135deg,
    transparent,
    transparent 2px,
    #7b828a 2px,
    #7b828a 3px
  );
}
</style>
