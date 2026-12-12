<script setup lang="ts">
const DIALOG_W = 300
const DIALOG_H = 148

const pos = ref<{ x: number, y: number } | null>(null)

function onContextMenu(e: MouseEvent) {
  e.preventDefault()
  const x = Math.min(e.clientX, window.innerWidth - DIALOG_W - 12)
  const y = Math.min(e.clientY, window.innerHeight - DIALOG_H - 12)
  pos.value = { x: Math.max(12, x), y: Math.max(12, y) }
}

function close() {
  pos.value = null
}

function onKeyDown(e: KeyboardEvent) {
  if (e.key === 'Escape') close()
}

onMounted(() => {
  document.addEventListener('contextmenu', onContextMenu)
  document.addEventListener('keydown', onKeyDown)
})

onUnmounted(() => {
  document.removeEventListener('contextmenu', onContextMenu)
  document.removeEventListener('keydown', onKeyDown)
})
</script>

<template>
  <Teleport to="body">
    <div
      v-if="pos"
      class="winerr-backdrop"
      @mousedown="close"
    >
      <div
        class="winerr"
        :style="{ left: `${pos.x}px`, top: `${pos.y}px` }"
        role="alertdialog"
        aria-label="Access is denied"
        @mousedown.stop
      >
        <div class="winerr-title">
          <span>System Error</span>
          <button
            class="winerr-x"
            aria-label="Close"
            @click="close"
          >
            &times;
          </button>
        </div>
        <div class="winerr-body">
          <div
            class="winerr-icon"
            aria-hidden="true"
          >
            <svg
              viewBox="0 0 24 24"
              width="30"
              height="30"
            >
              <circle
                cx="12"
                cy="12"
                r="11"
                fill="#d92b2b"
              />
              <path
                d="M8 8L16 16M16 8L8 16"
                stroke="#fff"
                stroke-width="2.4"
                stroke-linecap="round"
              />
            </svg>
          </div>
          <p>
            Access is denied.<br>
            This action has been logged.
          </p>
        </div>
        <div class="winerr-actions">
          <button
            class="winerr-ok"
            @click="close"
          >
            OK
          </button>
        </div>
      </div>
    </div>
  </Teleport>
</template>

<style>
.winerr-backdrop {
  position: fixed;
  inset: 0;
  z-index: 9999;
  cursor: default;
}
.winerr {
  position: fixed;
  width: 300px;
  background: #ece9d8;
  color: #111;
  border: 1px solid #0831d9;
  border-radius: 6px;
  box-shadow:
    0 3px 14px rgba(0, 0, 0, 0.55),
    inset 0 0 0 1px rgba(255, 255, 255, 0.6);
  font-family: Tahoma, "Segoe UI", Verdana, sans-serif;
  overflow: hidden;
  animation: winerr-in 0.12s ease-out;
}
@keyframes winerr-in {
  from { opacity: 0; transform: scale(0.96); }
  to { opacity: 1; transform: scale(1); }
}
.winerr-title {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 26px;
  padding: 0 4px 0 8px;
  background: linear-gradient(180deg, #2f6fe4 0%, #1c4fc7 45%, #0f3aa8 100%);
  color: #fff;
  font-size: 12px;
  font-weight: 700;
}
.winerr-x {
  width: 18px;
  height: 17px;
  border: 1px solid rgba(255, 255, 255, 0.7);
  border-radius: 2px;
  background: linear-gradient(180deg, #f2a09a 0%, #d9403a 100%);
  color: #fff;
  font-size: 12px;
  line-height: 1;
  cursor: pointer;
}
.winerr-body {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 16px 14px 10px;
}
.winerr-icon { flex-shrink: 0; }
.winerr-body p {
  margin: 2px 0 0;
  font-size: 12px;
  line-height: 1.5;
  color: #111;
}
.winerr-actions {
  display: flex;
  justify-content: center;
  padding: 4px 0 14px;
}
.winerr-ok {
  min-width: 72px;
  height: 22px;
  border: 1px solid #4b6fa8;
  border-radius: 3px;
  background: linear-gradient(180deg, #fefefe 0%, #e0e0e0 100%);
  color: #111;
  font-family: inherit;
  font-size: 11.5px;
  cursor: pointer;
}
.winerr-ok:hover { border-color: #2c4a80; }
.winerr-ok:active { background: linear-gradient(180deg, #d8d8d8 0%, #ececec 100%); }
</style>
