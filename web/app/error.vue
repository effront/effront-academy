<script setup lang="ts">
const props = defineProps<{
  error: {
    statusCode: number
    message: string
  }
}>()

const title = computed(() => {
  if (props.error.statusCode === 404) return 'Página não encontrada'
  if (props.error.statusCode === 403) return 'Acesso negado'
  if (props.error.statusCode === 500) return 'Erro interno'
  return 'Algo deu errado'
})

const description = computed(() => {
  if (props.error.statusCode === 404) return 'O endereço que você tentou acessar não existe ou foi movido.'
  if (props.error.statusCode === 403) return 'Você não tem permissão para acessar este recurso.'
  if (props.error.statusCode === 500) return 'Ocorreu um erro no servidor. Tente novamente em instantes.'
  return 'Ocorreu um erro inesperado. Tente novamente.'
})

const termLines = computed(() => [
  { prompt: true, text: `curl -I ${typeof window !== 'undefined' ? window.location.pathname : '/unknown'}` },
  { prompt: false, text: `HTTP/1.1 ${props.error.statusCode} ${title.value}` },
  { prompt: false, text: 'Connection: closed' },
  { prompt: true, text: '' }
])

function handleError() {
  clearError({ redirect: '/' })
}
</script>

<template>
  <div class="error-page">
    <!-- CRT scanlines -->
    <div
      class="crt-overlay"
      aria-hidden="true"
    />
    <div
      class="crt-vignette"
      aria-hidden="true"
    />

    <!-- Content -->
    <div class="error-content">
      <!-- Glitch code -->
      <div
        class="glitch-wrapper"
        aria-hidden="true"
      >
        <span
          class="glitch-text"
          :data-text="String(error.statusCode)"
        >{{ error.statusCode }}</span>
      </div>

      <!-- Terminal block -->
      <div class="terminal">
        <div class="terminal-header">
          <div class="terminal-dots">
            <span /><span /><span />
          </div>
          <span class="terminal-title">effront ~ error</span>
        </div>
        <div class="terminal-body">
          <div
            v-for="(line, i) in termLines"
            :key="i"
            class="term-line"
            :class="{ 'term-typing': i === termLines.length - 1 }"
          >
            <span
              v-if="line.prompt"
              class="term-prompt"
            >guest@effront:~$</span>
            <span :class="line.prompt ? 'term-cmd' : 'term-output'">{{ line.text }}</span>
            <span
              v-if="i === termLines.length - 1"
              class="term-cursor"
            />
          </div>
        </div>
      </div>

      <!-- Message -->
      <h1 class="error-title">
        {{ title }}
      </h1>
      <p class="error-desc">
        {{ description }}
      </p>

      <!-- Action -->
      <button
        class="error-btn"
        @click="handleError"
      >
        Voltar ao início
      </button>
    </div>
  </div>
</template>

<style scoped>
.error-page {
  min-height: 100vh;
  min-height: 100dvh;
  background: #09090b;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2rem 1.5rem;
  position: relative;
  overflow: hidden;
}

/* ---- CRT Effects ---- */
.crt-overlay {
  position: fixed;
  inset: 0;
  z-index: 10;
  pointer-events: none;
  background: repeating-linear-gradient(
    to bottom,
    transparent 0px,
    transparent 2px,
    rgba(0, 0, 0, 0.15) 2px,
    rgba(0, 0, 0, 0.15) 4px
  );
}

.crt-vignette {
  position: fixed;
  inset: 0;
  z-index: 9;
  pointer-events: none;
  background: radial-gradient(
    ellipse at center,
    transparent 50%,
    rgba(0, 0, 0, 0.6) 100%
  );
}

/* ---- Content ---- */
.error-content {
  position: relative;
  z-index: 5;
  display: flex;
  flex-direction: column;
  align-items: center;
  max-width: 32rem;
  width: 100%;
}

/* ---- Glitch Number ---- */
.glitch-wrapper {
  margin-bottom: 2rem;
  line-height: 1;
}

.glitch-text {
  position: relative;
  display: inline-block;
  font-family: 'JetBrains Mono', 'Fira Code', monospace;
  font-size: clamp(5rem, 15vw, 9rem);
  font-weight: 800;
  letter-spacing: -0.04em;
  color: rgba(255, 255, 255, 0.06);
  text-shadow: 0 0 40px rgba(255, 255, 255, 0.03);
}

.glitch-text::before,
.glitch-text::after {
  content: attr(data-text);
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  color: rgba(255, 255, 255, 0.06);
}

.glitch-text::before {
  animation: glitch-shift 3.2s steps(2) infinite;
  clip-path: polygon(0 0, 100% 0, 100% 35%, 0 35%);
  text-shadow: -2px 0 rgba(239, 68, 68, 0.3);
}

.glitch-text::after {
  animation: glitch-shift-alt 2.8s steps(2) infinite reverse;
  clip-path: polygon(0 65%, 100% 65%, 100% 100%, 0 100%);
  text-shadow: 2px 0 rgba(59, 130, 246, 0.3);
}

@keyframes glitch-shift {
  0%, 85%, 100% { transform: translate(0); }
  86% { transform: translate(-3px, 1px); }
  88% { transform: translate(3px, -1px); }
  90% { transform: translate(-1px, 2px); }
}

@keyframes glitch-shift-alt {
  0%, 80%, 100% { transform: translate(0); }
  81% { transform: translate(2px, 1px); }
  83% { transform: translate(-2px, -1px); }
  85% { transform: translate(1px, -2px); }
}

/* ---- Terminal ---- */
.terminal {
  width: 100%;
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 8px;
  overflow: hidden;
  margin-bottom: 2rem;
  background: rgba(255, 255, 255, 0.02);
}

.terminal-header {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.625rem 0.875rem;
  background: rgba(255, 255, 255, 0.03);
  border-bottom: 1px solid rgba(255, 255, 255, 0.06);
}

.terminal-dots {
  display: flex;
  gap: 6px;
}

.terminal-dots span {
  width: 10px;
  height: 10px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.08);
}

.terminal-title {
  font-family: 'JetBrains Mono', monospace;
  font-size: 0.6875rem;
  color: rgba(255, 255, 255, 0.3);
  letter-spacing: 0.02em;
}

.terminal-body {
  padding: 1rem 1.125rem;
  font-family: 'JetBrains Mono', monospace;
  font-size: 0.8125rem;
  line-height: 1.7;
}

.term-line {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-wrap: wrap;
}

.term-prompt {
  color: rgba(74, 222, 128, 0.7);
  white-space: nowrap;
  flex-shrink: 0;
}

.term-cmd {
  color: rgba(255, 255, 255, 0.6);
}

.term-output {
  color: rgba(239, 68, 68, 0.6);
}

.term-cursor {
  display: inline-block;
  width: 0.5rem;
  height: 1.1em;
  background: rgba(255, 255, 255, 0.5);
  animation: cursor-blink 1s steps(2) infinite;
  vertical-align: text-bottom;
}

@keyframes cursor-blink {
  0%, 100% { opacity: 1; }
  50% { opacity: 0; }
}

/* ---- Text ---- */
.error-title {
  font-family: 'Bricolage Grotesque', sans-serif;
  font-size: 1.375rem;
  font-weight: 700;
  letter-spacing: -0.02em;
  color: white;
  margin-bottom: 0.5rem;
  text-align: center;
}

.error-desc {
  font-size: 0.875rem;
  color: rgba(255, 255, 255, 0.35);
  text-align: center;
  line-height: 1.6;
  margin-bottom: 2rem;
}

/* ---- Button ---- */
.error-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.625rem 1.5rem;
  font-size: 0.8125rem;
  font-weight: 600;
  color: white;
  background: transparent;
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 6px;
  cursor: pointer;
  transition: border-color 0.2s, background-color 0.2s;
}

.error-btn:hover {
  border-color: rgba(255, 255, 255, 0.25);
  background: rgba(255, 255, 255, 0.04);
}

/* ---- Reduced motion ---- */
@media (prefers-reduced-motion: reduce) {
  .glitch-text::before,
  .glitch-text::after,
  .term-cursor {
    animation: none;
  }
  .term-cursor {
    opacity: 1;
  }
}
</style>
