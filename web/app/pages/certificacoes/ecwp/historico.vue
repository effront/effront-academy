<script setup lang="ts">
import { navigateTo, useHead } from '#app'
import type { ExamAttempt } from '~/composables/useExam'

definePageMeta({ middleware: ['auth'] })
useHead({ title: 'ECWP - Histórico de tentativas' })

const { $api } = useApi()
const { fetchHistory, startRetake } = useExam()

const attempts = ref<ExamAttempt[]>([])
const loading = ref(true)
const error = ref('')
const voucherCode = ref('')

try {
  const [hist, vouchers] = await Promise.all([
    fetchHistory(),
    $api<Array<{ code: string, status: string }>>('/v1/exam_vouchers')
  ])
  attempts.value = hist
  const active = vouchers.find(v => v.status === 'unused' || v.status === 'redeemed')
  if (active) voucherCode.value = active.code
} catch {
  error.value = 'Erro ao carregar histórico de tentativas.'
} finally {
  loading.value = false
}

const retakeLoading = ref(false)
const retakeError = ref('')

async function handleRetake() {
  retakeLoading.value = true
  retakeError.value = ''
  try {
    await startRetake(voucherCode.value)
    navigateTo('/certificacoes/ecwp/exam')
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    retakeError.value = err.data?.error?.message ?? 'Erro ao iniciar nova tentativa'
  } finally {
    retakeLoading.value = false
  }
}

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

function formatDate(dateStr: string | null) {
  if (!dateStr) return '-'
  return new Date(dateStr).toLocaleDateString('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })
}

const hasActiveAttempt = computed(() =>
  attempts.value.some(a => a.status === 'active' || a.status === 'pending')
)

const hasFailedAttempt = computed(() =>
  attempts.value.some(a => a.status === 'failed')
)

const canRetake = computed(() => hasFailedAttempt.value && !hasActiveAttempt.value)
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
          <span class="text-white/50">Histórico</span>
        </nav>

        <div class="flex items-center justify-between flex-wrap gap-4">
          <div>
            <h1
              class="text-2xl sm:text-3xl font-extrabold tracking-tight text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
            >
              Histórico de tentativas
            </h1>
            <p class="mt-1 text-sm text-white/40">
              Acompanhe o resultado de todas as suas tentativas do exame ECWP.
            </p>
          </div>
          <div class="flex items-center gap-3">
            <NuxtLink
              v-if="hasActiveAttempt"
              to="/certificacoes/ecwp/exam"
              class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)]"
            >
              <UIcon
                name="i-lucide-play"
                class="w-3.5 h-3.5"
              />
              Ir para o exame
            </NuxtLink>
          </div>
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
        Carregando histórico...
      </p>
    </div>

    <!-- Error -->
    <div
      v-else-if="error"
      class="max-w-5xl mx-auto px-6 py-12"
    >
      <div class="p-4 rounded-lg border border-red-500/20 bg-red-500/5 flex items-center gap-3">
        <UIcon
          name="i-lucide-alert-circle"
          class="w-5 h-5 text-red-400 shrink-0"
        />
        <p class="text-sm text-red-300">
          {{ error }}
        </p>
      </div>
    </div>

    <!-- Content -->
    <div
      v-else
      class="max-w-5xl mx-auto px-6 py-8"
    >
      <!-- Empty state -->
      <div
        v-if="!attempts.length"
        class="border border-dashed border-white/[0.08] rounded-xl p-12 text-center"
      >
        <UIcon
          name="i-lucide-clipboard-list"
          class="w-10 h-10 text-white/15 mx-auto mb-4"
        />
        <p class="text-sm text-white/42">
          Nenhuma tentativa de exame encontrada.
        </p>
        <p class="text-xs text-white/25 mt-2">
          Inicie seu exame ECWP na página da certificação.
        </p>
        <NuxtLink
          to="/certificacoes/ecwp"
          class="inline-flex items-center gap-2 px-5 py-2.5 mt-6 rounded-lg bg-white/[0.06] text-white font-bold text-xs border border-white/[0.1] transition-all duration-300 hover:bg-white/[0.1]"
        >
          <UIcon
            name="i-lucide-arrow-left"
            class="w-3.5 h-3.5"
          />
          Ir para ECWP
        </NuxtLink>
      </div>

      <!-- Attempt cards -->
      <div
        v-else
        class="space-y-4"
      >
        <div
          v-for="a in attempts"
          :key="a.hashid"
          class="rounded-xl overflow-hidden"
          style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
        >
          <div class="p-6">
            <!-- Header row -->
            <div class="flex items-center justify-between flex-wrap gap-3 mb-4">
              <div class="flex items-center gap-3">
                <span
                  class="text-sm font-bold text-white"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Tentativa #{{ a.attempt_number }}
                </span>
                <span
                  class="text-[10px] font-bold tracking-widest uppercase px-2 py-0.5 rounded-full border"
                  :class="statusColor.get(a.status) ?? 'text-white/45 bg-white/5 border-white/10'"
                >
                  {{ statusLabel.get(a.status) ?? a.status }}
                </span>
              </div>
              <div class="flex items-center gap-4">
                <span
                  v-if="a.score !== null"
                  class="text-lg font-extrabold tabular-nums"
                  :class="a.status === 'passed' ? 'text-green-400' : a.status === 'failed' ? 'text-red-400' : 'text-white'"
                >
                  {{ a.score }}%
                </span>
                <NuxtLink
                  v-if="a.status === 'active' || a.status === 'pending'"
                  to="/certificacoes/ecwp/exam"
                  class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-blue-500/10 text-blue-400 font-bold text-xs border border-blue-500/20 hover:bg-blue-500/15 transition-colors"
                >
                  <UIcon
                    name="i-lucide-play"
                    class="w-3 h-3"
                  />
                  Continuar
                </NuxtLink>
              </div>
            </div>

            <!-- Stats grid -->
            <div class="grid grid-cols-2 sm:grid-cols-4 gap-4">
              <div>
                <p
                  class="text-[10px] text-white/25 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Iniciado em
                </p>
                <p class="text-xs text-white/60 tabular-nums">
                  {{ formatDate(a.started_at) }}
                </p>
              </div>
              <div>
                <p
                  class="text-[10px] text-white/25 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Flags
                </p>
                <p class="text-xs text-white/60 tabular-nums">
                  {{ a.flags_submitted }} / {{ a.flags_total }}
                </p>
              </div>
              <div>
                <p
                  class="text-[10px] text-white/25 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Pontuação
                </p>
                <p class="text-xs text-white/60 tabular-nums">
                  {{ a.current_score }} / {{ a.max_score }} pts
                </p>
              </div>
              <div>
                <p
                  class="text-[10px] text-white/25 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Relatório
                </p>
                <p class="text-xs text-white/60">
                  {{ a.report_submitted_at ? 'Enviado' : 'Pendente' }}
                </p>
              </div>
            </div>

            <!-- Instructor feedback (failed) -->
            <div
              v-if="a.status === 'failed' && a.instructor_feedback"
              class="mt-4 pt-4 border-t border-white/[0.06]"
            >
              <div class="flex items-center gap-2 mb-2">
                <UIcon
                  name="i-lucide-message-square"
                  class="w-3.5 h-3.5 text-white/25"
                />
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Feedback do instrutor
                </p>
              </div>
              <p class="text-xs text-white/45 leading-relaxed whitespace-pre-line">
                {{ a.instructor_feedback }}
              </p>
            </div>

            <!-- Graded date (passed) -->
            <div
              v-if="a.status === 'passed' && a.graded_at"
              class="mt-4 pt-4 border-t border-white/[0.06] flex items-center justify-between"
            >
              <div class="flex items-center gap-2">
                <UIcon
                  name="i-lucide-badge-check"
                  class="w-4 h-4 text-green-400"
                />
                <span class="text-xs text-green-400 font-medium">Certificado emitido</span>
              </div>
              <span class="text-[10px] text-white/25 tabular-nums">
                {{ formatDate(a.graded_at) }}
              </span>
            </div>
          </div>
        </div>

        <!-- Retake button -->
        <div
          v-if="canRetake"
          class="mt-6 rounded-xl p-6 text-center"
          style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
        >
          <p class="text-sm text-white/50 mb-4">
            Você pode iniciar uma nova tentativa do exame.
          </p>
          <button
            class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)] disabled:opacity-40 disabled:cursor-not-allowed"
            :disabled="retakeLoading"
            @click="handleRetake"
          >
            <UIcon
              v-if="retakeLoading"
              name="i-lucide-loader-2"
              class="w-3.5 h-3.5 animate-spin"
            />
            <template v-else>
              <UIcon
                name="i-lucide-rotate-cw"
                class="w-3.5 h-3.5"
              />
              Iniciar nova tentativa
            </template>
          </button>
          <p
            v-if="retakeError"
            class="text-xs text-red-400 mt-3"
          >
            {{ retakeError }}
          </p>
        </div>
      </div>
    </div>
  </div>
</template>
