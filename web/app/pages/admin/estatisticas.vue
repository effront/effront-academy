<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

useHead({ title: 'Estatísticas - Admin' })

const { $api } = useApi()

interface ExamStats {
  vouchers: {
    total: number
    unused: number
    redeemed: number
    expired: number
    revoked: number
  }
  exams: {
    total: number
    pending: number
    active: number
    passed: number
    failed: number
    expired: number
  }
  pass_rate: number
  average_score: number
  revenue_cents: number
  recent_activity: Array<{
    type: string
    user_name: string
    certification: string
    timestamp: string
  }>
}

const serverError = ref(false)

const { data: stats } = useAsyncData('admin-exam-stats', () =>
  $api<ExamStats>('/v1/admin/certifications/stats').catch(() => {
    serverError.value = true
    return null
  }),
{ server: false }
)

function formatCurrency(value: number, currency: string | undefined): string {
  const cur = currency ?? 'BRL'
  return new Intl.NumberFormat('pt-BR', { style: 'currency', currency: cur }).format(value)
}

function formatDate(iso: string): string {
  return new Date(iso).toLocaleDateString('pt-BR', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  })
}

const activityTypeLabels = new Map<string, string>([
  ['voucher_redeemed', 'Voucher resgatado'],
  ['exam_started', 'Exame iniciado'],
  ['lab_completed', 'Lab concluído'],
  ['report_submitted', 'Relatório enviado'],
  ['grading_in_progress', 'Em avaliação'],
  ['exam_passed', 'Aprovado'],
  ['exam_failed', 'Reprovado'],
  ['exam_expired', 'Expirado']
])

const activityTypeColors = new Map<string, string>([
  ['voucher_redeemed', 'text-blue-400'],
  ['exam_started', 'text-amber-400'],
  ['lab_completed', 'text-white/60'],
  ['report_submitted', 'text-purple-400'],
  ['grading_in_progress', 'text-orange-400'],
  ['exam_passed', 'text-green-400'],
  ['exam_failed', 'text-red-400'],
  ['exam_expired', 'text-neutral-400']
])

function activityLabel(type: string): string {
  return activityTypeLabels.get(type) ?? type
}

function activityColor(type: string): string {
  return activityTypeColors.get(type) ?? 'text-white/50'
}
</script>

<template>
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
      Estatísticas
    </h1>
    <p class="text-sm text-white/30 mb-8">
      Métricas de certificações e exames
    </p>

    <!-- Server error -->
    <div
      v-if="serverError"
      class="mb-6 p-4 rounded-lg border border-red-500/20 bg-red-500/5 flex items-center gap-3"
    >
      <UIcon
        name="i-lucide-wifi-off"
        class="w-5 h-5 text-red-400 shrink-0"
      />
      <p class="text-sm text-red-300">
        Erro ao carregar estatísticas, verifique se o endpoint está disponível
      </p>
    </div>

    <!-- Loading -->
    <div
      v-if="!stats && !serverError"
      class="flex items-center justify-center py-20"
    >
      <div class="w-6 h-6 border-2 border-white/20 border-t-white/60 rounded-full animate-spin" />
    </div>

    <template v-if="stats">
      <!-- Voucher stats -->
      <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
        Vouchers
      </p>
      <div class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-8">
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-ticket"
              class="w-4 h-4 text-white/30"
            />
          </div>
          <p class="text-2xl font-bold text-white tabular-nums">
            {{ stats.vouchers.total }}
          </p>
          <p class="text-[10px] text-white/35 uppercase tracking-wider mt-1">
            Total
          </p>
        </div>
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-circle-check"
              class="w-4 h-4 text-green-400/60"
            />
          </div>
          <p class="text-2xl font-bold text-green-400 tabular-nums">
            {{ stats.vouchers.redeemed }}
          </p>
          <p class="text-[10px] text-green-400/50 uppercase tracking-wider mt-1">
            Resgatados
          </p>
        </div>
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-inbox"
              class="w-4 h-4 text-blue-400/60"
            />
          </div>
          <p class="text-2xl font-bold text-blue-400 tabular-nums">
            {{ stats.vouchers.unused }}
          </p>
          <p class="text-[10px] text-blue-400/50 uppercase tracking-wider mt-1">
            Não utilizados
          </p>
        </div>
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-clock"
              class="w-4 h-4 text-red-400/60"
            />
          </div>
          <p class="text-2xl font-bold text-red-400 tabular-nums">
            {{ stats.vouchers.expired }}
          </p>
          <p class="text-[10px] text-red-400/50 uppercase tracking-wider mt-1">
            Expirados
          </p>
        </div>
      </div>

      <!-- Exam stats -->
      <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
        Exames
      </p>
      <div class="grid grid-cols-2 sm:grid-cols-4 gap-4 mb-8">
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-play"
              class="w-4 h-4 text-white/30"
            />
          </div>
          <p class="text-2xl font-bold text-white tabular-nums">
            {{ stats.exams.total }}
          </p>
          <p class="text-[10px] text-white/35 uppercase tracking-wider mt-1">
            Total
          </p>
        </div>
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-check-circle"
              class="w-4 h-4 text-white/30"
            />
          </div>
          <p class="text-2xl font-bold text-white tabular-nums">
            {{ stats.exams.active }}
          </p>
          <p class="text-[10px] text-white/35 uppercase tracking-wider mt-1">
            Ativos
          </p>
        </div>
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-trophy"
              class="w-4 h-4 text-green-400/60"
            />
          </div>
          <p class="text-2xl font-bold text-green-400 tabular-nums">
            {{ stats.exams.passed }}
          </p>
          <p class="text-[10px] text-green-400/50 uppercase tracking-wider mt-1">
            Aprovados
          </p>
        </div>
        <div
          class="rounded-xl p-4"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-x-circle"
              class="w-4 h-4 text-red-400/60"
            />
          </div>
          <p class="text-2xl font-bold text-red-400 tabular-nums">
            {{ stats.exams.failed }}
          </p>
          <p class="text-[10px] text-red-400/50 uppercase tracking-wider mt-1">
            Reprovados
          </p>
        </div>
      </div>

      <!-- Key metrics row -->
      <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
        Métricas
      </p>
      <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 mb-8">
        <div
          class="rounded-xl p-5"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(245,158,11,0.06), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(245,158,11,0.15);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-percent"
              class="w-4 h-4 text-amber-400/60"
            />
          </div>
          <p class="text-3xl font-extrabold text-amber-400 tabular-nums">
            {{ stats.pass_rate.toFixed(1) }}%
          </p>
          <p class="text-[10px] text-amber-400/50 uppercase tracking-wider mt-1">
            Taxa de aprovação
          </p>
        </div>
        <div
          class="rounded-xl p-5"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-bar-chart-3"
              class="w-4 h-4 text-white/30"
            />
          </div>
          <p class="text-3xl font-extrabold text-white tabular-nums">
            {{ stats.average_score.toFixed(1) }}
          </p>
          <p class="text-[10px] text-white/35 uppercase tracking-wider mt-1">
            Nota média
          </p>
        </div>
        <div
          class="rounded-xl p-5"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(16,185,129,0.06), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(16,185,129,0.15);"
        >
          <div class="flex items-center gap-2 mb-2">
            <UIcon
              name="i-lucide-banknote"
              class="w-4 h-4 text-emerald-400/60"
            />
          </div>
          <p class="text-3xl font-extrabold text-emerald-400 tabular-nums">
            {{ formatCurrency(stats.revenue_cents / 100, 'BRL') }}
          </p>
          <p class="text-[10px] text-emerald-400/50 uppercase tracking-wider mt-1">
            Receita total
          </p>
        </div>
      </div>

      <!-- Recent activity -->
      <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
        Atividade recente
      </p>
      <div
        v-if="stats.recent_activity?.length"
        class="rounded-xl border border-white/[0.06] bg-white/[0.015] overflow-hidden"
      >
        <div
          v-for="(event, idx) in stats.recent_activity"
          :key="idx"
          class="flex items-center gap-4 px-5 py-3.5"
          :class="idx < stats.recent_activity.length - 1 ? 'border-b border-white/[0.06]' : ''"
        >
          <div class="flex-1 min-w-0">
            <div class="flex items-center gap-2">
              <span
                class="text-[10px] font-bold tracking-widest uppercase"
                :class="activityColor(event.type)"
              >
                {{ activityLabel(event.type) }}
              </span>
            </div>
            <p class="text-sm text-white/60 mt-0.5 truncate">
              {{ event.user_name }}
              <span
                v-if="event.certification"
                class="text-white/30"
              >
                - {{ event.certification }}
              </span>
            </p>
          </div>
          <span class="text-xs text-white/25 tabular-nums shrink-0">
            {{ formatDate(event.timestamp) }}
          </span>
        </div>
      </div>
      <div
        v-else
        class="rounded-xl border border-dashed border-white/[0.08] p-8 text-center"
      >
        <p class="text-xs text-white/30">
          Nenhuma atividade registrada
        </p>
      </div>
    </template>
  </div>
</template>
