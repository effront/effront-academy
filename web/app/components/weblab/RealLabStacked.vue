<script setup lang="ts">
// RealLabStacked - apresentacao empilhada do LAB REAL para telas estreitas/toque
// (sem janelas arrastaveis). Reusa o mesmo ciclo de vida (useLabSession) e os
// apps do desktop (status, terminal, objetivos, dicas), em cartoes legiveis.
import { computed, onMounted } from 'vue'
import { useLabSession } from '~/composables/useLabSession'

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

const checklist = computed<string[]>(() => props.frontMatter?.checklist ?? [])
const hints = computed<string[]>(() => props.frontMatter?.hints ?? [])

onMounted(() => {
  void lab.init()
})

function onStop(): void {
  const ok = window.confirm('Encerrar o laboratório? A máquina-alvo será desligada e o progresso não salvo será perdido.')
  if (!ok) return
  void lab.stopLab()
}

function restart(): void {
  lab.resetSession()
  void lab.startLab()
}

function start(): void {
  void lab.startLab()
}
</script>

<template>
  <div class="space-y-4">
    <!-- Carregando estado inicial -->
    <div
      v-if="lab.initialLoading.value"
      class="p-5 ef-card"
    >
      <div class="h-3.5 w-32 rounded bg-white/[0.06] animate-pulse" />
    </div>

    <!-- Sem VPN -->
    <div
      v-else-if="!lab.vpnConfig.value"
      class="p-5 ef-card"
    >
      <p class="text-sm font-bold text-white mb-1">
        VPN não configurada
      </p>
      <p class="text-xs text-white/35 mb-3">
        Configure sua VPN para acessar os laboratórios.
      </p>
      <NuxtLink
        to="/conectividade"
        class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-white/[0.06] border border-white/[0.08] text-xs font-bold text-white/70 hover:text-white transition-all"
      >
        <UIcon
          name="i-lucide-settings"
          class="w-3.5 h-3.5"
        />
        Configurar VPN
      </NuxtLink>
    </div>

    <!-- Provisionando -->
    <div
      v-else-if="lab.loading.value"
      class="p-5 ef-card"
    >
      <div class="flex items-center gap-3 mb-4">
        <UIcon
          name="i-lucide-loader-2"
          class="w-5 h-5 text-emerald-400 animate-spin"
        />
        <p class="text-sm font-bold text-white">
          {{ lab.provisionMessage.value }}
        </p>
      </div>
      <div class="w-full bg-white/[0.06] rounded-full h-2 overflow-hidden">
        <div
          class="h-full bg-emerald-500 rounded-full transition-all duration-500"
          :style="{ width: `${lab.provisionProgress.value}%` }"
        />
      </div>
    </div>

    <!-- Rodando: status + terminal + objetivos + dicas -->
    <template v-else-if="lab.status.value === 'running'">
      <div class="rounded-xl overflow-hidden border border-white/[0.08]">
        <LabStatusApp
          :session="lab.session.value"
          :timer-display="lab.timerDisplay.value"
          :timer-color="lab.timerColor.value"
          :copied="lab.copied.value"
          :extendable="lab.session.value?.extendable ?? false"
          @copy="lab.copyIp"
          @extend="lab.extendLab"
          @stop="onStop"
        />
      </div>

      <ClientOnly>
        <div
          class="rounded-xl overflow-hidden border border-white/[0.08]"
          style="height: 360px;"
        >
          <RealTerminalApp :ws-path="lab.terminalWsPath.value" />
        </div>
      </ClientOnly>

      <div
        v-if="checklist.length"
        class="rounded-xl overflow-hidden border border-white/[0.08]"
        style="min-height: 200px;"
      >
        <LabChecklistApp :items="checklist" />
      </div>

      <div
        v-if="hints.length"
        class="rounded-xl overflow-hidden border border-white/[0.08]"
        style="min-height: 160px;"
      >
        <LabHintsApp :items="hints" />
      </div>
    </template>

    <!-- Expirado / falhou -->
    <div
      v-else-if="lab.status.value === 'expired' || lab.status.value === 'failed'"
      class="p-5 ef-card"
    >
      <p class="text-sm font-bold text-white mb-1">
        {{ lab.status.value === 'expired' ? 'Lab expirado' : 'Falha ao provisionar' }}
      </p>
      <p class="text-xs text-white/35 mb-4">
        {{ lab.status.value === 'expired' ? 'O tempo da sessão acabou.' : 'Não foi possível iniciar o ambiente.' }}
      </p>
      <button
        class="flex items-center justify-center gap-2 w-full px-4 py-2.5 rounded-lg bg-white/[0.06] border border-white/[0.08] text-xs font-bold text-white/60 hover:text-white transition-all"
        @click="restart"
      >
        <UIcon
          name="i-lucide-rotate-cw"
          class="w-3.5 h-3.5"
        />
        Iniciar novamente
      </button>
    </div>

    <!-- Idle: iniciar -->
    <div
      v-else
      class="relative overflow-hidden rounded-xl"
      style="background: linear-gradient(135deg, rgba(16,185,129,0.08) 0%, rgba(16,185,129,0.02) 50%, rgba(0,0,0,0) 100%); border: 1px solid rgba(16,185,129,0.15);"
    >
      <div class="p-5">
        <div class="flex items-center gap-3 mb-4">
          <div class="w-8 h-8 rounded-lg bg-emerald-500/10 flex items-center justify-center">
            <UIcon
              name="i-lucide-server"
              class="w-4 h-4 text-emerald-400"
            />
          </div>
          <div>
            <p class="text-sm font-bold text-white">
              Laboratório disponível
            </p>
            <p class="text-xs text-white/35">
              Inicie uma máquina-alvo isolada para praticar
            </p>
          </div>
        </div>
        <button
          class="flex items-center justify-center gap-2 w-full px-4 py-3 rounded-lg bg-emerald-500 text-black font-bold text-sm transition-all duration-300 hover:bg-emerald-400"
          @click="start"
        >
          <UIcon
            name="i-lucide-play"
            class="w-4 h-4"
          />
          Iniciar Lab
        </button>
      </div>
    </div>
  </div>
</template>
