<script setup lang="ts">
// Barra de timer estilo Timer Café (HUD flutuante no topo do desktop do lab real),
// homenagem ao timer de LAN house. Mostra o tempo restante da sessao e traz os
// controles (adicionar 1h / encerrar) como os botoezinhos da barra original.
const props = defineProps<{
  timerDisplay: string
  station: string
  targetIp: string
  copied: boolean
  extendable: boolean
}>()

const emit = defineEmits<{
  extend: []
  stop: []
  copy: []
}>()
</script>

<template>
  <div class="ef-cafebar">
    <span class="ef-cafebar__brand">Timer Café</span>
    <span class="ef-cafebar__sep" />
    <span class="ef-cafebar__label">ALVO</span>
    <span class="ef-cafebar__ip">{{ props.targetIp }}</span>
    <button
      type="button"
      class="ef-cafebar__copy"
      :title="props.copied ? 'Copiado' : 'Copiar IP do alvo'"
      aria-label="Copiar IP do alvo"
      @click="emit('copy')"
    >
      <UIcon
        :name="props.copied ? 'i-lucide-check' : 'i-lucide-copy'"
        class="w-3 h-3"
      />
    </button>
    <span class="ef-cafebar__sep" />
    <span class="ef-cafebar__label">RESTANTE</span>
    <span class="ef-cafebar__time">{{ props.timerDisplay }}</span>
    <span class="ef-cafebar__sep" />
    <span class="ef-cafebar__label">EST.</span>
    <span class="ef-cafebar__station">{{ props.station }}</span>
    <div class="ef-cafebar__btns">
      <button
        type="button"
        class="ef-cafebar__btn"
        :disabled="!props.extendable"
        :title="props.extendable ? 'Adicionar 1 hora' : 'Limite de tempo da sessão atingido'"
        aria-label="Adicionar 1 hora"
        @click="emit('extend')"
      >
        <UIcon
          name="i-lucide-plus"
          class="w-3 h-3"
        />
      </button>
      <button
        type="button"
        class="ef-cafebar__btn ef-cafebar__btn--stop"
        title="Encerrar laboratório"
        aria-label="Encerrar laboratório"
        @click="emit('stop')"
      >
        <UIcon
          name="i-lucide-x"
          class="w-3 h-3"
        />
      </button>
    </div>
  </div>
</template>

<style scoped>
.ef-cafebar {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 3px 5px 3px 10px;
  font-family: "Tahoma", "Segoe UI", system-ui, sans-serif;
  color: #fff;
  background: linear-gradient(180deg, #4b82f5 0%, #2b5fc0 100%);
  border: 1px solid;
  border-color: #9cc0ff #16407f #16407f #9cc0ff;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.4);
}

.ef-cafebar__brand {
  font-size: 11px;
  font-weight: 800;
  font-style: italic;
  letter-spacing: 0.04em;
  text-shadow: 1px 1px 0 rgba(0, 0, 0, 0.25);
}

.ef-cafebar__sep {
  width: 1px;
  height: 16px;
  background: rgba(255, 255, 255, 0.35);
}

.ef-cafebar__label {
  font-size: 9px;
  font-weight: 700;
  letter-spacing: 0.08em;
  color: #cfe0ff;
}

.ef-cafebar__ip {
  font-family: "Courier New", monospace;
  font-size: 13px;
  font-weight: 700;
  color: #eaf2ff;
}

.ef-cafebar__copy {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 20px;
  height: 18px;
  color: #16305f;
  background: linear-gradient(180deg, #e8eef7, #c3cfe0);
  border: 1px solid;
  border-color: #fff #16407f #16407f #fff;
  cursor: pointer;
}

.ef-cafebar__copy:active {
  border-color: #16407f #fff #fff #16407f;
}

.ef-cafebar__time {
  font-family: "Courier New", monospace;
  font-size: 13px;
  font-weight: 700;
  font-variant-numeric: tabular-nums;
}

.ef-cafebar__station {
  font-size: 12px;
  font-weight: 700;
}

.ef-cafebar__btns {
  display: inline-flex;
  gap: 3px;
  margin-left: 2px;
}

.ef-cafebar__btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 20px;
  height: 18px;
  color: #16231a;
  background: linear-gradient(180deg, #e8eef7, #c3cfe0);
  border: 1px solid;
  border-color: #fff #16407f #16407f #fff;
  cursor: pointer;
}

.ef-cafebar__btn:active {
  border-color: #16407f #fff #fff #16407f;
}

.ef-cafebar__btn:disabled {
  opacity: 0.45;
  cursor: not-allowed;
}

.ef-cafebar__btn--stop {
  color: #7a1010;
  background: linear-gradient(180deg, #f6cfcf, #e49a9a);
}
</style>
