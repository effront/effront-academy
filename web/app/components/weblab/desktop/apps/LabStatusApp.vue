<script setup lang="ts">
// App "Alvo & Status" do desktop de lab real: mostra o IP-alvo (com copiar), as
// portas expostas, o tempo restante e as acoes da sessao (+1h / encerrar). E a
// parte de "lab ativo" que antes vivia no menu lateral, agora como janela.
import type { LabSession } from '~/composables/useLabSession'

// controls=false esconde o timer e as acoes (+1h/encerrar), usado no desktop onde
// a barra do Timer Cafe ja traz esses controles; no mobile fica tudo visivel.
withDefaults(defineProps<{
  session: LabSession | null
  timerDisplay: string
  timerColor: string
  copied: boolean
  controls?: boolean
  extendable?: boolean
}>(), { controls: true, extendable: true })

const emit = defineEmits<{
  copy: []
  extend: []
  stop: []
}>()
</script>

<template>
  <div
    v-if="session"
    class="ef-labstatus"
  >
    <div class="ef-labstatus__head">
      <span class="ef-labstatus__dot" />
      <span class="ef-labstatus__title">Lab ativo</span>
      <span
        v-if="controls"
        class="ef-labstatus__timer"
        :class="timerColor"
      >{{ timerDisplay }}</span>
    </div>

    <div class="ef-labstatus__row">
      <div>
        <p class="ef-labstatus__label">
          Target IP
        </p>
        <p class="ef-labstatus__ip">
          {{ session.target_ip }}
        </p>
      </div>
      <button
        type="button"
        class="ef-labstatus__copy"
        @click="emit('copy')"
      >
        <UIcon
          :name="copied ? 'i-lucide-check' : 'i-lucide-copy'"
          class="w-3 h-3"
        />
        {{ copied ? 'Copiado' : 'Copiar' }}
      </button>
    </div>

    <div
      v-if="session.template?.exposed_ports?.length"
      class="ef-labstatus__ports"
    >
      <span class="ef-labstatus__label">Portas</span>
      <div class="ef-labstatus__chips">
        <span
          v-for="port in session.template.exposed_ports"
          :key="port"
          class="ef-labstatus__chip"
        >{{ port }}</span>
      </div>
    </div>

    <div
      v-if="controls"
      class="ef-labstatus__actions"
    >
      <button
        type="button"
        class="ef-labstatus__btn"
        :disabled="!extendable"
        :title="extendable ? '' : 'Limite de tempo da sessão atingido'"
        @click="emit('extend')"
      >
        <UIcon
          name="i-lucide-clock"
          class="w-3.5 h-3.5"
        />
        +1 hora
      </button>
      <button
        type="button"
        class="ef-labstatus__btn ef-labstatus__btn--danger"
        @click="emit('stop')"
      >
        <UIcon
          name="i-lucide-square"
          class="w-3.5 h-3.5"
        />
        Encerrar
      </button>
    </div>
  </div>
</template>

<style scoped>
.ef-labstatus {
  display: flex;
  flex-direction: column;
  gap: 14px;
  height: 100%;
  padding: 16px;
  overflow-y: auto;
  background: #0c0f12;
  color: #e9eef2;
  font-family: "Segoe UI", system-ui, sans-serif;
}

.ef-labstatus__head {
  display: flex;
  align-items: center;
  gap: 8px;
}

.ef-labstatus__dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #34d399;
  box-shadow: 0 0 8px rgba(52, 211, 153, 0.8);
  animation: ef-labstatus-pulse 1.6s ease-in-out infinite;
}

.ef-labstatus__title {
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.18em;
  text-transform: uppercase;
  color: rgba(52, 211, 153, 0.75);
}

.ef-labstatus__timer {
  margin-left: auto;
  font-family: "Courier New", monospace;
  font-size: 14px;
  font-variant-numeric: tabular-nums;
}

.ef-labstatus__row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 12px;
  border-radius: 10px;
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.06);
}

.ef-labstatus__label {
  font-size: 10px;
  font-weight: 700;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: rgba(255, 255, 255, 0.28);
  margin-bottom: 3px;
}

.ef-labstatus__ip {
  font-family: "Courier New", monospace;
  font-size: 15px;
  font-weight: 700;
  color: #fff;
}

.ef-labstatus__copy {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 6px 10px;
  border-radius: 7px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.55);
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.08);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.ef-labstatus__copy:hover {
  color: #fff;
  border-color: rgba(255, 255, 255, 0.16);
}

.ef-labstatus__ports {
  display: flex;
  flex-direction: column;
  gap: 7px;
}

.ef-labstatus__chips {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

.ef-labstatus__chip {
  font-family: "Courier New", monospace;
  font-size: 12px;
  padding: 3px 9px;
  border-radius: 6px;
  color: rgba(255, 255, 255, 0.6);
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid rgba(255, 255, 255, 0.07);
}

.ef-labstatus__actions {
  display: flex;
  gap: 8px;
  margin-top: auto;
}

.ef-labstatus__btn {
  flex: 1;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  padding: 10px;
  border-radius: 9px;
  font-size: 12px;
  font-weight: 700;
  color: rgba(255, 255, 255, 0.55);
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid rgba(255, 255, 255, 0.08);
  cursor: pointer;
  transition: color 0.15s ease, border-color 0.15s ease;
}

.ef-labstatus__btn:hover {
  color: #fff;
  border-color: rgba(255, 255, 255, 0.16);
}

.ef-labstatus__btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.ef-labstatus__btn--danger {
  color: rgba(248, 113, 113, 0.7);
  background: rgba(239, 68, 68, 0.1);
  border-color: rgba(239, 68, 68, 0.2);
}

.ef-labstatus__btn--danger:hover {
  color: #f87171;
  border-color: rgba(239, 68, 68, 0.35);
}

@keyframes ef-labstatus-pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.4; }
}

@media (prefers-reduced-motion: reduce) {
  .ef-labstatus__dot { animation: none; }
}
</style>
