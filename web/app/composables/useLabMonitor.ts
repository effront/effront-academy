import { computed, onBeforeUnmount, ref } from 'vue'
import type { LabSession } from './labSessionTypes'

export type LabScreen = 'off' | 'bootanim' | 'login' | 'novpn' | 'connecting' | 'desktop' | 'expired' | 'failed'

interface LabMonitorDeps {
  status: () => LabSession['status'] | null
  loading: () => boolean
  vpnOk: () => boolean
  onStart: () => void
}

// Maquina de estados do "monitor" retro do lab real: liga/desliga (standby), boot
// curto, login do Timer Cafe e, ja conectado, deriva a tela a partir do estado do
// lab. Extraido do RealLabDesktop para separar a casca visual do fluxo de energia.
export function useLabMonitor({ status, loading, vpnOk, onStart }: LabMonitorDeps) {
  // Monitor comeca DESLIGADO. Ligar mostra o login; so depois de "Conectar"
  // (entered) o aluno entra no desktop. As infos do lab carregam em segundo plano
  // enquanto o monitor esta off, entao nao ha atraso ao entrar.
  const powered = ref(false)
  const booting = ref(false)
  const entered = ref(false)
  let bootTimer: ReturnType<typeof setTimeout> | null = null

  const screen = computed<LabScreen>(() => {
    if (!powered.value && !booting.value) return 'off'
    if (booting.value) return 'bootanim'
    if (!entered.value) return 'login'
    if (!vpnOk()) return 'novpn'
    if (loading()) return 'connecting'
    const st = status()
    if (st === 'running') return 'desktop'
    if (st === 'expired') return 'expired'
    if (st === 'failed' || st === 'terminated') return 'failed'
    return 'connecting'
  })

  const screenOn = computed(() => powered.value || booting.value)

  function powerOn(): void {
    if (powered.value || booting.value) return
    // Se o lab ja esta de pe e o aluno ja tinha entrado, religar o monitor volta
    // direto pro desktop, sem reprisar a BIOS nem o login.
    if (entered.value && status() === 'running') {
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
    if (!vpnOk()) return
    entered.value = true
    if (status() === 'running' || loading()) return
    onStart()
  }

  onBeforeUnmount(() => {
    if (bootTimer) clearTimeout(bootTimer)
  })

  return { powered, booting, entered, screen, screenOn, powerOn, onPower, onConnect }
}
