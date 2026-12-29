<script setup lang="ts">
import { computed } from 'vue'
import { navigateTo, useHead } from '#app'
import type { ExamAttempt, FlagResult } from '~/composables/useExam'

definePageMeta({ middleware: ['auth'] })
useHead({ title: 'Exame ECWP - Painel' })

const { fetchCurrent, submitFlag, uploadReport, fetchLabStatus, resetLab } = useExam()

const attempt = ref<ExamAttempt | null>(null)
const loading = ref(true)
const error = ref('')

try {
  attempt.value = await fetchCurrent()
} catch {
  error.value = 'Nenhum exame ativo encontrado.'
} finally {
  loading.value = false
}

if (!attempt.value && !loading.value) {
  navigateTo('/certificacoes/ecwp')
}

// Timer
const now = ref(Date.now())
let timerInterval: ReturnType<typeof setInterval> | null = null

onMounted(() => {
  timerInterval = setInterval(() => {
    now.value = Date.now()
  }, 1000)
})

onUnmounted(() => {
  if (timerInterval) clearInterval(timerInterval)
})

function computeRemaining(deadline: string) {
  const diff = new Date(deadline).getTime() - now.value
  if (diff <= 0) return { expired: true, days: 0, hours: 0, minutes: 0, seconds: 0, total: 0 }
  const days = Math.floor(diff / 86400000)
  const hours = Math.floor((diff % 86400000) / 3600000)
  const minutes = Math.floor((diff % 3600000) / 60000)
  const seconds = Math.floor((diff % 60000) / 1000)
  return { expired: false, days, hours, minutes, seconds, total: diff }
}

const labRemaining = computed(() => {
  if (!attempt.value) return null
  return computeRemaining(attempt.value.lab_expires_at)
})

const reportRemaining = computed(() => {
  if (!attempt.value) return null
  return computeRemaining(attempt.value.report_deadline)
})

function timerColor(remaining: ReturnType<typeof computeRemaining> | null) {
  if (!remaining) return 'text-white/60'
  if (remaining.expired) return 'text-red-400'
  if (remaining.total < 6 * 3600000) return 'text-red-400'
  if (remaining.total < 24 * 3600000) return 'text-yellow-400'
  return 'text-white/60'
}

function formatTimer(r: ReturnType<typeof computeRemaining> | null) {
  if (!r) return '--:--:--:--'
  if (r.expired) return 'Expirado'
  const pad = (n: number) => String(n).padStart(2, '0')
  return `${r.days}d ${pad(r.hours)}:${pad(r.minutes)}:${pad(r.seconds)}`
}

// Flag submission
const flagInputs = ref(new Map<string, string>())
const flagLoading = ref(new Map<string, boolean>())
const flagResults = ref(new Map<string, FlagResult>())
const flagErrors = ref(new Map<string, string>())

async function handleSubmitFlag(flagId: string) {
  const value = flagInputs.value.get(flagId)?.trim()
  if (!value) return

  flagLoading.value.set(flagId, true)
  flagErrors.value.delete(flagId)
  flagResults.value.delete(flagId)

  try {
    const result = await submitFlag(flagId, value)
    flagResults.value.set(flagId, result)
    if (result.correct && attempt.value) {
      attempt.value.current_score = result.current_score
      attempt.value.max_score = result.max_score
      const flag = attempt.value.flags?.find(f => f.hashid === flagId)
      if (flag) {
        flag.submitted = true
        flag.submitted_at = new Date().toISOString()
      }
    }
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    flagErrors.value.set(flagId, err.data?.error?.message ?? 'Erro ao enviar flag')
  } finally {
    flagLoading.value.set(flagId, false)
  }
}

// Report upload
const reportFile = ref<File | null>(null)
const reportUploading = ref(false)
const reportError = ref('')
const reportSuccess = ref(false)

function onFileChange(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return
  if (file.type !== 'application/pdf') {
    reportError.value = 'Apenas arquivos PDF são aceitos.'
    reportFile.value = null
    return
  }
  if (file.size > 50 * 1024 * 1024) {
    reportError.value = 'O arquivo deve ter no máximo 50MB.'
    reportFile.value = null
    return
  }
  reportError.value = ''
  reportFile.value = file
}

async function handleUploadReport() {
  if (!reportFile.value) return
  reportUploading.value = true
  reportError.value = ''
  reportSuccess.value = false

  try {
    const result = await uploadReport(reportFile.value)
    reportSuccess.value = true
    if (attempt.value) {
      attempt.value.report_submitted_at = result.submitted_at
    }
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    reportError.value = err.data?.error?.message ?? 'Erro ao enviar relatório'
  } finally {
    reportUploading.value = false
  }
}

// Lab status
interface LabStatus {
  status: string
  target_ips: Record<string, string>
  resets_count: number
  max_resets: number
}
const lab = ref<LabStatus | null>(null)
const labLoading = ref(false)
const labResetting = ref(false)
const labResetError = ref('')

function loadLabStatus(): Promise<void> {
  labLoading.value = true
  return fetchLabStatus()
    .then((status) => {
      lab.value = status
    })
    .catch(() => {
      lab.value = null
    })
    .finally(() => {
      labLoading.value = false
    })
}

async function handleResetLab() {
  labResetting.value = true
  labResetError.value = ''
  try {
    const result = await resetLab()
    if (lab.value) {
      lab.value.resets_count = result.resets_count
      lab.value.status = result.status
    }
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    labResetError.value = err.data?.error?.message ?? 'Erro ao resetar lab'
  } finally {
    labResetting.value = false
  }
}

if (attempt.value) {
  void loadLabStatus()
}

// Engagement letter toggle
const letterOpen = ref(false)

// Score percentage
const scorePct = computed(() => {
  if (!attempt.value || attempt.value.max_score === 0) return 0
  return Math.round((attempt.value.current_score / attempt.value.max_score) * 100)
})

// Status helpers
const statusColor = new Map<string, string>([
  ['pending', 'text-yellow-400 bg-yellow-500/10 border-yellow-500/20'],
  ['active', 'text-blue-400 bg-blue-500/10 border-blue-500/20'],
  ['lab_completed', 'text-cyan-400 bg-cyan-500/10 border-cyan-500/20'],
  ['report_submitted', 'text-purple-400 bg-purple-500/10 border-purple-500/20'],
  ['grading', 'text-orange-400 bg-orange-500/10 border-orange-500/20'],
  ['passed', 'text-green-400 bg-green-500/10 border-green-500/20'],
  ['failed', 'text-red-400 bg-red-500/10 border-red-500/20'],
  ['expired', 'text-neutral-400 bg-neutral-500/10 border-neutral-500/20']
])

const statusLabel = new Map<string, string>([
  ['pending', 'Pendente'],
  ['active', 'Em andamento'],
  ['lab_completed', 'Lab concluído'],
  ['report_submitted', 'Relatório enviado'],
  ['grading', 'Em avaliação'],
  ['passed', 'Aprovado'],
  ['failed', 'Reprovado'],
  ['expired', 'Expirado']
])

// Expiracao efetiva, derivada dos timestamps (o job de expiracao pode nao ter
// rodado ainda, entao nao dependemos so do enum de status). Espelha o backend:
// FlagSubmissionService exige status active + lab ativo; ReportUploadService
// exige status active/lab_completed + prazo do relatorio no futuro.
const labExpired = computed(() => labRemaining.value?.expired ?? false)
const reportExpired = computed(() => reportRemaining.value?.expired ?? false)

const canSubmitFlags = computed(() =>
  attempt.value?.status === 'active' && !labExpired.value)

const canUploadReport = computed(() =>
  !!attempt.value
  && ['active', 'lab_completed'].includes(attempt.value.status)
  && !reportExpired.value)

// Status mostrado no badge: se os prazos ja venceram mas o enum ainda nao virou
// (job nao rodou), mostramos "Expirado" em vez de "Em andamento".
const TERMINAL_STATUSES = ['report_submitted', 'grading', 'passed', 'failed', 'expired']
const effectiveStatus = computed(() => {
  const s = attempt.value?.status ?? ''
  if (s && !TERMINAL_STATUSES.includes(s) && reportExpired.value) return 'expired'
  return s
})

const sortedFlags = computed(() => {
  if (!attempt.value) return []
  return [...(attempt.value.flags ?? [])].sort((a, b) => a.order_position - b.order_position)
})
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Header -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_60%_50%_at_50%_0%,rgba(255,255,255,0.03)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-5xl mx-auto px-6 pt-10 pb-8">
        <!-- Breadcrumb -->
        <nav class="flex items-center gap-2 text-xs text-white/30 mb-6">
          <NuxtLink
            to="/certificacoes"
            class="hover:text-white/60 transition-colors flex items-center gap-1"
          >
            <UIcon
              name="i-lucide-award"
              class="w-3 h-3"
            />
            Certificações
          </NuxtLink>
          <UIcon
            name="i-lucide-chevron-right"
            class="w-3 h-3 text-white/15"
          />
          <NuxtLink
            to="/certificacoes/ecwp"
            class="hover:text-white/60 transition-colors"
          >
            ECWP
          </NuxtLink>
          <UIcon
            name="i-lucide-chevron-right"
            class="w-3 h-3 text-white/15"
          />
          <span class="text-white/50">Exame</span>
        </nav>

        <div class="flex items-center justify-between flex-wrap gap-4">
          <div>
            <h1
              class="text-2xl sm:text-3xl font-extrabold tracking-tight text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
            >
              Painel do exame
            </h1>
            <p
              v-if="attempt"
              class="mt-1 text-sm text-white/40"
            >
              Tentativa #{{ attempt.attempt_number }} - {{ attempt.certification.abbreviation }}
            </p>
          </div>

          <!-- Status badge -->
          <span
            v-if="attempt"
            class="text-xs font-bold tracking-widest uppercase px-3 py-1.5 rounded-full border"
            :class="statusColor.get(effectiveStatus) ?? 'text-white/45 bg-white/5 border-white/10'"
          >
            {{ statusLabel.get(effectiveStatus) ?? effectiveStatus }}
          </span>
        </div>
      </div>
    </div>

    <!-- Loading -->
    <div
      v-if="loading"
      class="max-w-5xl mx-auto px-6 py-20 text-center"
    >
      <UIcon
        name="i-lucide-loader-2"
        class="w-6 h-6 animate-spin text-white/20 mx-auto mb-3"
      />
      <p class="text-sm text-white/30">
        Carregando exame...
      </p>
    </div>

    <!-- Error -->
    <div
      v-else-if="error && !attempt"
      class="max-w-5xl mx-auto px-6 py-20 text-center"
    >
      <UIcon
        name="i-lucide-alert-circle"
        class="w-8 h-8 text-white/15 mx-auto mb-3"
      />
      <p class="text-sm text-white/40 mb-4">
        {{ error }}
      </p>
      <NuxtLink
        to="/certificacoes/ecwp"
        class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white/[0.06] text-white font-bold text-xs border border-white/[0.1] transition-all duration-300 hover:bg-white/[0.1]"
      >
        <UIcon
          name="i-lucide-arrow-left"
          class="w-3.5 h-3.5"
        />
        Voltar para ECWP
      </NuxtLink>
    </div>

    <!-- Exam panel -->
    <div
      v-else-if="attempt"
      class="max-w-5xl mx-auto px-6 py-8"
    >
      <div class="grid lg:grid-cols-3 gap-8">
        <!-- Main content (2/3) -->
        <div class="lg:col-span-2 space-y-8">
          <!-- Timers -->
          <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div
              class="rounded-xl p-5"
              style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
            >
              <div class="flex items-center gap-2 mb-3">
                <UIcon
                  name="i-lucide-server"
                  class="w-4 h-4 text-white/25"
                />
                <p
                  class="text-[10px] text-white/35 uppercase tracking-wider font-bold"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Lab expira em
                </p>
              </div>
              <p
                class="text-xl font-bold tabular-nums"
                :class="timerColor(labRemaining)"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ formatTimer(labRemaining) }}
              </p>
            </div>
            <div
              class="rounded-xl p-5"
              style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
            >
              <div class="flex items-center gap-2 mb-3">
                <UIcon
                  name="i-lucide-file-text"
                  class="w-4 h-4 text-white/25"
                />
                <p
                  class="text-[10px] text-white/35 uppercase tracking-wider font-bold"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Prazo do relatório
                </p>
              </div>
              <p
                class="text-xl font-bold tabular-nums"
                :class="timerColor(reportRemaining)"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ formatTimer(reportRemaining) }}
              </p>
            </div>
          </div>

          <!-- Flags section -->
          <div>
            <h2
              class="text-lg font-bold text-white mb-4"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Flags
            </h2>
            <div
              v-if="!canSubmitFlags && ['active', 'lab_completed'].includes(attempt.status)"
              class="flex items-center gap-2 mb-4 px-4 py-3 rounded-lg bg-red-500/[0.06] border border-red-500/15"
            >
              <UIcon
                name="i-lucide-lock"
                class="w-4 h-4 text-red-400 shrink-0"
              />
              <span class="text-xs text-red-300">
                {{ labExpired ? 'O tempo do lab expirou, o envio de flags foi encerrado.' : 'O envio de flags não está disponível.' }}
              </span>
            </div>
            <div class="space-y-3">
              <div
                v-for="flag in sortedFlags"
                :key="flag.hashid"
                class="rounded-xl p-5"
                style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
              >
                <div class="flex items-center justify-between mb-3">
                  <div class="flex items-center gap-3">
                    <span
                      class="text-xs font-bold text-white/25 tracking-widest"
                      style="font-family: 'JetBrains Mono', monospace;"
                    >
                      #{{ flag.order_position }}
                    </span>
                    <span class="text-sm font-semibold text-white">{{ flag.label }}</span>
                  </div>
                  <div class="flex items-center gap-2">
                    <span
                      class="text-xs font-bold text-white/40 tabular-nums"
                      style="font-family: 'JetBrains Mono', monospace;"
                    >
                      {{ flag.points }} pts
                    </span>
                    <UIcon
                      v-if="flag.submitted"
                      name="i-lucide-check-circle-2"
                      class="w-4 h-4 text-green-400"
                    />
                  </div>
                </div>

                <!-- Submitted state -->
                <div
                  v-if="flag.submitted"
                  class="flex items-center gap-2 px-3 py-2 rounded-lg bg-green-500/5 border border-green-500/10"
                >
                  <UIcon
                    name="i-lucide-check"
                    class="w-3.5 h-3.5 text-green-400 shrink-0"
                  />
                  <span class="text-xs text-green-400 font-medium">Flag enviada</span>
                  <span
                    v-if="flag.submitted_at"
                    class="text-[10px] text-white/25 ml-auto tabular-nums"
                    style="font-family: 'JetBrains Mono', monospace;"
                  >
                    {{ new Date(flag.submitted_at).toLocaleString('pt-BR') }}
                  </span>
                </div>

                <!-- Input state -->
                <div
                  v-else
                  class="space-y-2"
                >
                  <div class="flex gap-2">
                    <input
                      :value="flagInputs.get(flag.hashid) ?? ''"
                      type="text"
                      placeholder="EFFRONT{...}"
                      :disabled="!canSubmitFlags"
                      class="flex-1 bg-white/[0.04] border border-white/[0.08] rounded-lg px-3 py-2 text-xs text-white placeholder-white/20 focus:outline-none focus:border-white/15 transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                      style="font-family: 'JetBrains Mono', monospace;"
                      @input="(e: Event) => flagInputs.set(flag.hashid, (e.target as HTMLInputElement).value)"
                      @keyup.enter="handleSubmitFlag(flag.hashid)"
                    >
                    <button
                      class="px-4 py-2 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 disabled:opacity-40 disabled:cursor-not-allowed shrink-0"
                      :disabled="!canSubmitFlags || !flagInputs.get(flag.hashid)?.trim() || flagLoading.get(flag.hashid)"
                      @click="handleSubmitFlag(flag.hashid)"
                    >
                      <UIcon
                        v-if="flagLoading.get(flag.hashid)"
                        name="i-lucide-loader-2"
                        class="w-3.5 h-3.5 animate-spin"
                      />
                      <span v-else>Enviar</span>
                    </button>
                  </div>

                  <!-- Flag result feedback -->
                  <div
                    v-if="flagResults.get(flag.hashid)"
                    class="flex items-center gap-2 px-3 py-2 rounded-lg"
                    :class="flagResults.get(flag.hashid)?.correct
                      ? 'bg-green-500/5 border border-green-500/10'
                      : 'bg-red-500/5 border border-red-500/10'"
                  >
                    <UIcon
                      :name="flagResults.get(flag.hashid)?.correct ? 'i-lucide-check' : 'i-lucide-x'"
                      class="w-3.5 h-3.5 shrink-0"
                      :class="flagResults.get(flag.hashid)?.correct ? 'text-green-400' : 'text-red-400'"
                    />
                    <span
                      class="text-xs font-medium"
                      :class="flagResults.get(flag.hashid)?.correct ? 'text-green-400' : 'text-red-400'"
                    >
                      {{ flagResults.get(flag.hashid)?.correct ? `Correto! +${flagResults.get(flag.hashid)?.points} pontos` : 'Flag incorreta' }}
                    </span>
                  </div>

                  <!-- Flag error -->
                  <p
                    v-if="flagErrors.get(flag.hashid)"
                    class="text-xs text-red-400 px-1"
                  >
                    {{ flagErrors.get(flag.hashid) }}
                  </p>
                </div>
              </div>

              <p
                v-if="!sortedFlags.length"
                class="text-sm text-white/30 py-4"
              >
                Nenhuma flag configurada para este exame.
              </p>
            </div>
          </div>

          <!-- Report upload -->
          <div>
            <h2
              class="text-lg font-bold text-white mb-4"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Relatório
            </h2>
            <div
              class="rounded-xl p-5"
              style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
            >
              <!-- Already submitted -->
              <div
                v-if="attempt.report_submitted_at"
                class="flex items-center gap-3"
              >
                <div class="w-10 h-10 rounded-lg bg-green-500/10 flex items-center justify-center shrink-0">
                  <UIcon
                    name="i-lucide-file-check-2"
                    class="w-5 h-5 text-green-400"
                  />
                </div>
                <div>
                  <p class="text-sm font-semibold text-green-400">
                    Relatório enviado
                  </p>
                  <p class="text-[10px] text-white/30 tabular-nums">
                    {{ new Date(attempt.report_submitted_at).toLocaleString('pt-BR') }}
                  </p>
                </div>
              </div>

              <!-- Upload form -->
              <div v-else>
                <div
                  v-if="!canUploadReport"
                  class="flex items-center gap-2 mb-4 px-4 py-3 rounded-lg bg-red-500/[0.06] border border-red-500/15"
                >
                  <UIcon
                    name="i-lucide-lock"
                    class="w-4 h-4 text-red-400 shrink-0"
                  />
                  <span class="text-xs text-red-300">
                    {{ reportExpired ? 'O prazo para envio do relatório expirou.' : 'O envio de relatório não está disponível nesta etapa.' }}
                  </span>
                </div>
                <p class="text-xs text-white/40 mb-4">
                  Envie seu relatório em formato PDF (máximo 50MB), contendo sumário executivo, metodologia, vulnerabilidades encontradas com evidências, classificação CVSS e recomendações.
                </p>
                <div class="flex items-center gap-3 flex-wrap">
                  <label class="flex-1 min-w-0 cursor-pointer">
                    <div class="flex items-center gap-2 px-4 py-3 rounded-lg border border-dashed border-white/[0.12] hover:border-white/[0.2] transition-colors bg-white/[0.02]">
                      <UIcon
                        name="i-lucide-upload"
                        class="w-4 h-4 text-white/30 shrink-0"
                      />
                      <span class="text-xs text-white/40 truncate">
                        {{ reportFile ? reportFile.name : 'Selecionar PDF...' }}
                      </span>
                    </div>
                    <input
                      type="file"
                      accept=".pdf,application/pdf"
                      class="hidden"
                      :disabled="!canUploadReport"
                      @change="onFileChange"
                    >
                  </label>
                  <button
                    class="px-5 py-3 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 disabled:opacity-40 disabled:cursor-not-allowed shrink-0"
                    :disabled="!reportFile || reportUploading || !canUploadReport"
                    @click="handleUploadReport"
                  >
                    <UIcon
                      v-if="reportUploading"
                      name="i-lucide-loader-2"
                      class="w-3.5 h-3.5 animate-spin"
                    />
                    <span v-else>Enviar relatório</span>
                  </button>
                </div>
                <p
                  v-if="reportError"
                  class="text-xs text-red-400 mt-2"
                >
                  {{ reportError }}
                </p>
                <div
                  v-if="reportSuccess"
                  class="flex items-center gap-2 mt-2 text-green-400"
                >
                  <UIcon
                    name="i-lucide-check"
                    class="w-3.5 h-3.5"
                  />
                  <span class="text-xs font-medium">Relatório enviado com sucesso</span>
                </div>
              </div>
            </div>
          </div>

          <!-- Engagement letter -->
          <div v-if="attempt.engagement_letter">
            <button
              class="flex items-center gap-2 text-sm font-semibold text-white/60 hover:text-white transition-colors"
              @click="letterOpen = !letterOpen"
            >
              <UIcon
                :name="letterOpen ? 'i-lucide-chevron-down' : 'i-lucide-chevron-right'"
                class="w-4 h-4"
              />
              Carta de engajamento
            </button>
            <div
              v-if="letterOpen"
              class="mt-3 rounded-xl p-5 text-sm text-white/50 leading-relaxed whitespace-pre-line"
              style="background: rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
            >
              {{ attempt.engagement_letter }}
            </div>
          </div>
        </div>

        <!-- Sidebar (1/3) -->
        <div class="space-y-5">
          <!-- Score card -->
          <div
            class="relative overflow-hidden p-6 rounded-xl text-center"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div
              class="absolute inset-0 pointer-events-none"
              style="background: radial-gradient(circle 200px at 50% 30%, rgba(255,255,255,0.04) 0%, transparent 70%);"
            />
            <!-- Progress ring -->
            <div class="relative w-28 h-28 mx-auto mb-4">
              <svg
                viewBox="0 0 36 36"
                class="w-28 h-28 -rotate-90"
              >
                <circle
                  cx="18"
                  cy="18"
                  r="15.9155"
                  fill="none"
                  stroke="rgba(255,255,255,0.06)"
                  stroke-width="2"
                />
                <circle
                  cx="18"
                  cy="18"
                  r="15.9155"
                  fill="none"
                  :stroke="scorePct >= 70 ? '#22c55e' : '#eab308'"
                  stroke-width="2.5"
                  :stroke-dasharray="`${scorePct}, 100`"
                  stroke-linecap="round"
                  class="transition-all duration-700"
                />
              </svg>
              <div class="absolute inset-0 flex flex-col items-center justify-center">
                <span class="text-2xl font-extrabold text-white tabular-nums">{{ scorePct }}%</span>
                <span class="text-[9px] text-white/25 uppercase tracking-wider mt-0.5">pontuação</span>
              </div>
            </div>
            <p
              class="text-xs text-white/30 tabular-nums"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              {{ attempt.current_score }} / {{ attempt.max_score }} pontos
            </p>
            <p class="text-[10px] text-white/20 mt-1 tabular-nums">
              {{ (attempt.flags ?? []).filter(f => f.submitted).length }} de {{ (attempt.flags ?? []).length }} flags
            </p>
          </div>

          <!-- Lab status -->
          <div
            class="p-5 rounded-xl"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-server"
                class="w-4 h-4 text-white/25"
              />
              <p
                class="text-[10px] font-bold tracking-widest uppercase text-white/35"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                Ambiente de lab
              </p>
            </div>

            <div
              v-if="labLoading"
              class="flex items-center gap-2"
            >
              <UIcon
                name="i-lucide-loader-2"
                class="w-3.5 h-3.5 animate-spin text-white/20"
              />
              <span class="text-xs text-white/30">Carregando...</span>
            </div>

            <template v-else-if="lab">
              <!-- Lab status indicator -->
              <div class="flex items-center gap-2 mb-3">
                <div
                  class="w-2 h-2 rounded-full"
                  :class="lab.status === 'running' ? 'bg-green-400 animate-pulse' : lab.status === 'provisioning' ? 'bg-yellow-400 animate-pulse' : 'bg-white/20'"
                />
                <span
                  class="text-xs font-medium"
                  :class="lab.status === 'running' ? 'text-green-400' : lab.status === 'provisioning' ? 'text-yellow-400' : 'text-white/40'"
                >
                  {{ lab.status === 'running' ? 'Ativo' : lab.status === 'provisioning' ? 'Provisionando...' : lab.status === 'no_session' ? 'Sem sessão' : lab.status }}
                </span>
              </div>

              <!-- Target IPs -->
              <div
                v-if="lab.target_ips && Object.keys(lab.target_ips).length > 0"
                class="space-y-1.5 mb-4"
              >
                <div
                  v-for="(ip, app) in lab.target_ips"
                  :key="app"
                  class="flex items-center justify-between"
                >
                  <span class="text-[10px] text-white/35">{{ app }}</span>
                  <span
                    class="text-[10px] text-white/50 font-medium tabular-nums"
                    style="font-family: 'JetBrains Mono', monospace;"
                  >
                    {{ ip }}
                  </span>
                </div>
              </div>

              <!-- Reset button -->
              <div class="pt-3 border-t border-white/[0.06]">
                <div class="flex items-center justify-between mb-2">
                  <span class="text-[10px] text-white/25">Resets: {{ lab.resets_count }}/{{ lab.max_resets }}</span>
                </div>
                <button
                  class="w-full px-3 py-2 rounded-lg bg-white/[0.06] border border-white/[0.08] text-xs font-medium text-white/50 hover:text-white hover:bg-white/[0.1] transition-all disabled:opacity-30 disabled:cursor-not-allowed"
                  :disabled="labResetting || lab.resets_count >= lab.max_resets || labExpired"
                  @click="handleResetLab"
                >
                  <UIcon
                    v-if="labResetting"
                    name="i-lucide-loader-2"
                    class="w-3 h-3 animate-spin inline mr-1"
                  />
                  <UIcon
                    v-else
                    name="i-lucide-refresh-cw"
                    class="w-3 h-3 inline mr-1"
                  />
                  Resetar ambiente
                </button>
                <p
                  v-if="labResetError"
                  class="text-[10px] text-red-400 mt-1.5"
                >
                  {{ labResetError }}
                </p>
              </div>
            </template>

            <p
              v-else
              class="text-xs text-white/35 leading-relaxed"
            >
              O ambiente de lab será disponibilizado quando o exame for iniciado.
            </p>
          </div>

          <!-- Quick links -->
          <div
            class="p-5 rounded-xl"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-link"
                class="w-4 h-4 text-white/25"
              />
              <p
                class="text-[10px] font-bold tracking-widest uppercase text-white/35"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                Links
              </p>
            </div>
            <div class="space-y-2">
              <NuxtLink
                to="/certificacoes/ecwp"
                class="flex items-center gap-2 text-xs text-white/40 hover:text-white/70 transition-colors"
              >
                <UIcon
                  name="i-lucide-arrow-left"
                  class="w-3 h-3"
                />
                Página da ECWP
              </NuxtLink>
              <NuxtLink
                to="/certificacoes/ecwp/historico"
                class="flex items-center gap-2 text-xs text-white/40 hover:text-white/70 transition-colors"
              >
                <UIcon
                  name="i-lucide-history"
                  class="w-3 h-3"
                />
                Histórico de tentativas
              </NuxtLink>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
