<script setup lang="ts">
// Tela de "Login de Acesso" estilo Timer Café (homenagem ao software de LAN house
// da FAD Softwares). Aparece quando o monitor do lab liga: o aluno "conecta" com
// a credencial ja preenchida e so entao entra no desktop do lab real. E so a
// casca nostalgica - nenhuma credencial real trafega aqui.
const props = defineProps<{
  service: string
  nick: string
  station: string
  vpnOk: boolean
}>()

const emit = defineEmits<{
  connect: []
}>()

function onPrimary(): void {
  emit('connect')
}
</script>

<template>
  <div class="ef-cafe">
    <div class="ef-cafe__banner">
      Timer Café
    </div>

    <div class="ef-cafe__grid">
      <div class="ef-cafe__login">
        <div class="ef-cafe__titlebar">
          Login de Acesso
        </div>
        <div class="ef-cafe__side">
          TIMER CAFÉ
        </div>

        <div class="ef-cafe__body">
          <fieldset class="ef-cafe__field">
            <legend>Escolha seu serviço</legend>
            <div class="ef-cafe__select">
              <span>{{ props.service }}</span>
              <UIcon
                name="i-lucide-chevron-down"
                class="w-3 h-3"
              />
            </div>
          </fieldset>

          <fieldset class="ef-cafe__field">
            <legend>Clientes cadastrados</legend>
            <label class="ef-cafe__line">
              <span class="ef-cafe__lbl">Nick:</span>
              <input
                class="ef-cafe__input ef-cafe__input--active"
                type="text"
                :value="props.nick"
                readonly
              >
            </label>
            <label class="ef-cafe__line">
              <span class="ef-cafe__lbl">Código:</span>
              <input
                class="ef-cafe__input"
                type="password"
                value="labaccess"
                readonly
              >
            </label>
          </fieldset>

          <p
            v-if="!props.vpnOk"
            class="ef-cafe__warn"
          >
            VPN não configurada. Configure para conectar.
          </p>

          <div class="ef-cafe__foot">
            <span class="ef-cafe__brandlink">effront.gg</span>
            <NuxtLink
              v-if="!props.vpnOk"
              to="/conectividade"
              class="ef-cafe__connect"
            >
              <UIcon
                name="i-lucide-settings"
                class="w-3 h-3"
              />
              Configurar VPN
            </NuxtLink>
            <button
              v-else
              type="button"
              class="ef-cafe__connect"
              @click="onPrimary"
            >
              <UIcon
                name="i-lucide-check"
                class="w-3 h-3"
              />
              Conectar
            </button>
          </div>
        </div>
      </div>
    </div>

    <div class="ef-cafe__station">
      {{ props.station }}
    </div>
    <div class="ef-cafe__logo">
      <span class="ef-cafe__logo-main">EFFRONT</span>
      <span class="ef-cafe__logo-sub">LabNet</span>
    </div>
  </div>
</template>

<style scoped>
.ef-cafe {
  position: relative;
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background:
    linear-gradient(180deg, #aebfe6 0%, #8ea4d8 45%, #7f98d2 100%);
  font-family: "Tahoma", "Segoe UI", system-ui, sans-serif;
}

.ef-cafe::before {
  content: "";
  position: absolute;
  inset: 44px 0 56px;
  pointer-events: none;
  background-image:
    linear-gradient(rgba(255, 255, 255, 0.22) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255, 255, 255, 0.22) 1px, transparent 1px);
  background-size: 34px 34px;
}

.ef-cafe__banner {
  flex-shrink: 0;
  height: 56px;
  display: flex;
  align-items: center;
  padding: 0 28px;
  font-size: clamp(22px, 4vw, 40px);
  font-weight: 800;
  font-style: italic;
  letter-spacing: 0.14em;
  color: #fff;
  text-shadow: 2px 2px 0 rgba(0, 0, 0, 0.18);
  background: linear-gradient(180deg, #3f78d6, #2b5fc0);
  border-bottom: 3px solid #f0a83a;
}

.ef-cafe__grid {
  position: relative;
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  min-height: 0;
}

.ef-cafe__login {
  position: relative;
  width: 300px;
  padding-left: 26px;
  background: #ece9d8;
  border: 2px solid;
  border-color: #fff #808080 #808080 #fff;
  box-shadow: 0 10px 26px rgba(0, 0, 0, 0.35);
}

.ef-cafe__titlebar {
  padding: 3px 8px;
  margin-left: -26px;
  font-size: 11px;
  font-weight: 700;
  color: #fff;
  background: linear-gradient(90deg, #1f4fd0, #4b82f5);
}

.ef-cafe__side {
  position: absolute;
  top: 22px;
  left: 0;
  width: 26px;
  bottom: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  writing-mode: vertical-rl;
  transform: rotate(180deg);
  font-size: 10px;
  font-weight: 700;
  letter-spacing: 0.12em;
  color: #cfd6dd;
  background: #3a3f45;
}

.ef-cafe__body {
  padding: 10px 12px 12px;
}

.ef-cafe__field {
  margin: 0 0 10px;
  padding: 6px 9px 9px;
  border: 1px solid #b7b4a6;
}

.ef-cafe__field legend {
  padding: 0 4px;
  font-size: 11px;
  color: #2a2f35;
}

.ef-cafe__select {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 3px 6px;
  font-size: 11px;
  color: #1a1d21;
  background: #fff;
  border: 1px solid;
  border-color: #808080 #fff #fff #808080;
}

.ef-cafe__line {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 6px;
}

.ef-cafe__lbl {
  width: 48px;
  font-size: 11px;
  color: #2a2f35;
  text-align: right;
}

.ef-cafe__input {
  flex: 1;
  padding: 3px 5px;
  font-size: 11px;
  color: #1a1d21;
  background: #fff;
  border: 1px solid;
  border-color: #808080 #fff #fff #808080;
}

.ef-cafe__input--active {
  outline: 1px solid #f0a83a;
}

.ef-cafe__warn {
  margin: 0 0 8px;
  font-size: 10.5px;
  color: #a23b00;
}

.ef-cafe__foot {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}

.ef-cafe__brandlink {
  font-size: 10px;
  color: #2b5fc0;
  text-decoration: underline;
}

.ef-cafe__connect {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 11px;
  font-size: 11px;
  font-weight: 700;
  color: #16231a;
  background: linear-gradient(180deg, #d7f0c0, #a9d98a);
  border: 1px solid;
  border-color: #fff #4e7a36 #4e7a36 #fff;
  cursor: pointer;
  text-decoration: none;
}

.ef-cafe__connect:active {
  border-color: #4e7a36 #fff #fff #4e7a36;
}

.ef-cafe__station {
  position: absolute;
  left: 18px;
  bottom: 6px;
  font-size: clamp(30px, 6vw, 64px);
  font-weight: 800;
  font-style: italic;
  color: #fff;
  text-shadow: 2px 2px 0 rgba(0, 0, 0, 0.2);
  line-height: 1;
}

.ef-cafe__logo {
  position: absolute;
  right: 18px;
  bottom: 12px;
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  line-height: 1;
}

.ef-cafe__logo-main {
  font-size: 18px;
  font-weight: 800;
  letter-spacing: 0.1em;
  color: #fff;
  text-shadow: 1px 1px 0 rgba(0, 0, 0, 0.25);
}

.ef-cafe__logo-sub {
  font-size: 11px;
  font-style: italic;
  color: #e9f0ff;
}
</style>
