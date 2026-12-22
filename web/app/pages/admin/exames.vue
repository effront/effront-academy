<script setup lang="ts">
definePageMeta({ middleware: ['auth', 'admin'], layout: 'admin' })

const { $api } = useApi()

interface ExamFlag {
  hashid: string
  label: string
  points: number
  submitted: boolean
  submitted_at: string | null
  order_position: number
}

interface ExamAttempt {
  hashid: string
  user: { id: string, name: string, email: string }
  certification: { hashid: string, title: string, abbreviation: string }
  attempt_number: number
  status: string
  score: number | null
  started_at: string
  completed_at: string | null
  current_score: number
  max_score: number
  report_submitted_at: string | null
  has_report?: boolean
  flags?: ExamFlag[]
  instructor_feedback: string | null
}

const { data: attempts, refresh } = useAsyncData('admin-exames', () =>
  $api<ExamAttempt[]>('/v1/admin/exam_attempts'),
{ server: false }
)

const statusFilter = ref('')

const statusColor = new Map<string, string>([
  ['pending', 'text-yellow-400'],
  ['in_progress', 'text-blue-400'],
  ['report_submitted', 'text-purple-400'],
  ['grading', 'text-orange-400'],
  ['passed', 'text-green-400'],
  ['failed', 'text-red-400'],
  ['expired', 'text-neutral-400']
])

const statusLabel = new Map<string, string>([
  ['pending', 'Pendente'],
  ['in_progress', 'Em andamento'],
  ['report_submitted', 'Relatório enviado'],
  ['grading', 'Em avaliação'],
  ['passed', 'Aprovado'],
  ['failed', 'Reprovado'],
  ['expired', 'Expirado']
])

const statusOptions = [
  { value: '', label: 'Todos' },
  { value: 'pending', label: 'Pendente' },
  { value: 'in_progress', label: 'Em andamento' },
  { value: 'report_submitted', label: 'Relatório enviado' },
  { value: 'grading', label: 'Em avaliação' },
  { value: 'passed', label: 'Aprovado' },
  { value: 'failed', label: 'Reprovado' },
  { value: 'expired', label: 'Expirado' }
]

const filtered = computed(() => {
  const list = attempts.value ?? []
  if (!statusFilter.value) return list
  return list.filter(a => a.status === statusFilter.value)
})

// Detail modal
const selectedAttempt = ref<ExamAttempt | null>(null)
const detailOpen = ref(false)

function openDetail(attempt: ExamAttempt) {
  // Abre com o resumo da lista e busca o detalhe (flags, relatorio, feedback),
  // que so vem do endpoint show.
  selectedAttempt.value = attempt
  detailOpen.value = true
  $api<ExamAttempt>(`/v1/admin/exam_attempts/${attempt.hashid}`)
    .then((detail) => {
      selectedAttempt.value = detail
    })
    .catch(() => { /* mantem o resumo se o detalhe falhar */ })
}

const reportDownloading = ref(false)

function downloadReport() {
  const attempt = selectedAttempt.value
  if (!attempt || reportDownloading.value) return
  reportDownloading.value = true
  $api<{ report_url: string }>(`/v1/admin/exam_attempts/${attempt.hashid}/report`)
    .then((res) => {
      window.open(res.report_url, '_blank', 'noopener')
    })
    .catch(() => { /* sem relatorio ou expirou */ })
    .finally(() => {
      reportDownloading.value = false
    })
}

function closeDetail() {
  detailOpen.value = false
  selectedAttempt.value = null
  gradeScore.value = null
  gradeFeedback.value = ''
  gradeError.value = ''
}

// Grading
const gradeScore = ref<number | null>(null)
const gradeFeedback = ref('')
const gradeLoading = ref(false)
const gradeError = ref('')

async function gradeAttempt(result: 'passed' | 'failed') {
  if (!selectedAttempt.value) return
  if (gradeScore.value === null) {
    gradeError.value = 'Informe a nota'
    return
  }
  gradeLoading.value = true
  gradeError.value = ''

  try {
    await $api(`/v1/admin/exam_attempts/${selectedAttempt.value.hashid}/grade`, {
      method: 'PATCH',
      body: {
        score: gradeScore.value,
        feedback: gradeFeedback.value,
        result
      }
    })
    closeDetail()
    await refresh()
  } catch (e: unknown) {
    const err = e as { data?: { error?: { message?: string } } }
    gradeError.value = err.data?.error?.message ?? 'Erro ao avaliar tentativa'
  } finally {
    gradeLoading.value = false
  }
}

function formatDate(dateStr: string | null) {
  if (!dateStr) return '-'
  return new Date(dateStr).toLocaleDateString('pt-BR')
}
</script>

<template>
  <div>
    <h1 class="text-2xl font-bold tracking-tight text-white mb-6">
      Exames
    </h1>

    <div class="flex items-center justify-between mb-6 gap-4 flex-wrap">
      <div class="flex items-center gap-3">
        <p class="text-xs text-white/42 tabular-nums">
          {{ filtered.length }} tentativas
        </p>
        <select
          v-model="statusFilter"
          class="bg-[#18181b] border border-[#27272a] rounded-md px-2 py-1 text-xs text-white focus:outline-none"
        >
          <option
            v-for="opt in statusOptions"
            :key="opt.value"
            :value="opt.value"
          >
            {{ opt.label }}
          </option>
        </select>
      </div>
    </div>

    <div class="overflow-x-auto">
      <table class="w-full text-sm">
        <thead>
          <tr class="border-b-2 border-[#27272a]">
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Usuário
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Certificação
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Tentativa
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Status
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Nota
            </th>
            <th class="text-left font-semibold text-white p-3 bg-white/[0.03]">
              Iniciado em
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="a in filtered"
            :key="a.hashid"
            class="border-b border-white/[0.08] hover:bg-white/[0.03] transition-colors cursor-pointer"
            @click="openDetail(a)"
          >
            <td class="p-3">
              <p class="text-white font-medium text-sm">
                {{ a.user.name }}
              </p>
              <p class="text-neutral-500 text-xs font-mono">
                {{ a.user.email }}
              </p>
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase text-white/60"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ a.certification.abbreviation }}
              </span>
            </td>
            <td class="p-3 text-neutral-400 text-xs tabular-nums font-mono">
              #{{ a.attempt_number }}
            </td>
            <td class="p-3">
              <span
                class="text-[10.5px] font-bold tracking-widest uppercase"
                :class="statusColor.get(a.status) ?? 'text-white/45'"
              >
                {{ statusLabel.get(a.status) ?? a.status }}
              </span>
            </td>
            <td class="p-3 text-neutral-400 text-xs tabular-nums">
              {{ a.score !== null ? `${a.score}%` : '-' }}
            </td>
            <td class="p-3 text-neutral-400 text-xs tabular-nums">
              {{ formatDate(a.started_at) }}
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <p
      v-if="!filtered.length"
      class="text-sm text-white/42 mt-4"
    >
      Nenhuma tentativa de exame encontrada.
    </p>

    <!-- Detail / Grading modal -->
    <Teleport to="body">
      <Transition name="fade">
        <div
          v-if="detailOpen && selectedAttempt"
          class="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex items-center justify-center p-4"
          @click.self="closeDetail"
        >
          <div
            class="w-full max-w-2xl max-h-[85vh] overflow-y-auto rounded-xl"
            style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.1); box-shadow: 0 25px 60px rgba(0,0,0,0.5);"
          >
            <!-- Modal header -->
            <div class="flex items-center justify-between p-6 border-b border-white/[0.06]">
              <div>
                <h2 class="text-lg font-bold text-white">
                  Tentativa #{{ selectedAttempt.attempt_number }}
                </h2>
                <p class="text-xs text-white/40 mt-0.5">
                  {{ selectedAttempt.certification.abbreviation }} - {{ selectedAttempt.user.name }}
                </p>
              </div>
              <button
                class="text-white/30 hover:text-white transition-colors"
                @click="closeDetail"
              >
                <UIcon
                  name="i-lucide-x"
                  class="w-5 h-5"
                />
              </button>
            </div>

            <div class="p-6 space-y-6">
              <!-- User info -->
              <div>
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-3"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Candidato
                </p>
                <div class="flex items-center gap-3">
                  <div class="w-8 h-8 rounded-full bg-white/[0.06] flex items-center justify-center">
                    <UIcon
                      name="i-lucide-user"
                      class="w-4 h-4 text-white/30"
                    />
                  </div>
                  <div>
                    <p class="text-sm font-medium text-white">
                      {{ selectedAttempt.user.name }}
                    </p>
                    <p
                      class="text-xs text-white/35"
                      style="font-family: 'JetBrains Mono', monospace;"
                    >
                      {{ selectedAttempt.user.email }}
                    </p>
                  </div>
                </div>
              </div>

              <!-- Attempt info -->
              <div>
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-3"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Informações
                </p>
                <div class="grid grid-cols-2 sm:grid-cols-3 gap-3">
                  <div class="rounded-lg p-3 bg-white/[0.03]">
                    <p class="text-[10px] text-white/25 mb-1">
                      Status
                    </p>
                    <span
                      class="text-xs font-bold tracking-wider uppercase"
                      :class="statusColor.get(selectedAttempt.status) ?? 'text-white/45'"
                    >
                      {{ statusLabel.get(selectedAttempt.status) ?? selectedAttempt.status }}
                    </span>
                  </div>
                  <div class="rounded-lg p-3 bg-white/[0.03]">
                    <p class="text-[10px] text-white/25 mb-1">
                      Pontuação
                    </p>
                    <p class="text-xs text-white font-bold tabular-nums">
                      {{ selectedAttempt.current_score }} / {{ selectedAttempt.max_score }}
                    </p>
                  </div>
                  <div class="rounded-lg p-3 bg-white/[0.03]">
                    <p class="text-[10px] text-white/25 mb-1">
                      Iniciado em
                    </p>
                    <p class="text-xs text-white/60 tabular-nums">
                      {{ formatDate(selectedAttempt.started_at) }}
                    </p>
                  </div>
                  <div class="rounded-lg p-3 bg-white/[0.03]">
                    <p class="text-[10px] text-white/25 mb-1">
                      Relatório
                    </p>
                    <p class="text-xs text-white/60">
                      {{ selectedAttempt.report_submitted_at ? 'Enviado' : 'Pendente' }}
                    </p>
                  </div>
                  <div
                    v-if="selectedAttempt.score !== null"
                    class="rounded-lg p-3 bg-white/[0.03]"
                  >
                    <p class="text-[10px] text-white/25 mb-1">
                      Nota final
                    </p>
                    <p class="text-xs text-white font-bold tabular-nums">
                      {{ selectedAttempt.score }}%
                    </p>
                  </div>
                </div>
              </div>

              <!-- Report download -->
              <div v-if="selectedAttempt.has_report">
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-3"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Relatório
                </p>
                <button
                  :disabled="reportDownloading"
                  class="inline-flex items-center gap-2 px-4 py-2 rounded-lg bg-white/[0.06] text-white/70 text-xs font-medium border border-white/[0.1] hover:bg-white/[0.1] transition-colors disabled:opacity-50"
                  @click="downloadReport"
                >
                  <UIcon
                    :name="reportDownloading ? 'i-lucide-loader-2' : 'i-lucide-download'"
                    class="w-3.5 h-3.5"
                    :class="{ 'animate-spin': reportDownloading }"
                  />
                  Baixar relatório
                </button>
              </div>

              <!-- Flags -->
              <div>
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-3"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Flags ({{ (selectedAttempt.flags ?? []).filter(f => f.submitted).length }}/{{ (selectedAttempt.flags ?? []).length }})
                </p>
                <div class="space-y-2">
                  <div
                    v-for="flag in [...(selectedAttempt.flags ?? [])].sort((a, b) => a.order_position - b.order_position)"
                    :key="flag.hashid"
                    class="flex items-center justify-between px-3 py-2 rounded-lg bg-white/[0.03]"
                  >
                    <div class="flex items-center gap-3">
                      <UIcon
                        :name="flag.submitted ? 'i-lucide-check-circle-2' : 'i-lucide-circle'"
                        class="w-3.5 h-3.5 shrink-0"
                        :class="flag.submitted ? 'text-green-400' : 'text-white/15'"
                      />
                      <span class="text-xs text-white/60">{{ flag.label }}</span>
                    </div>
                    <div class="flex items-center gap-3">
                      <span
                        class="text-[10px] text-white/30 tabular-nums"
                        style="font-family: 'JetBrains Mono', monospace;"
                      >
                        {{ flag.points }} pts
                      </span>
                      <span
                        v-if="flag.submitted && flag.submitted_at"
                        class="text-[10px] text-white/20 tabular-nums"
                      >
                        {{ formatDate(flag.submitted_at) }}
                      </span>
                    </div>
                  </div>
                </div>
              </div>

              <!-- Grading form -->
              <div
                v-if="selectedAttempt.status === 'report_submitted' || selectedAttempt.status === 'grading'"
                class="pt-4 border-t border-white/[0.06]"
              >
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-4"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Avaliação
                </p>

                <div class="space-y-4">
                  <div>
                    <label class="text-xs text-white/50 mb-1.5 block">Nota (0-100)</label>
                    <input
                      v-model.number="gradeScore"
                      type="number"
                      min="0"
                      max="100"
                      placeholder="70"
                      class="w-full bg-white/[0.04] border border-white/[0.08] rounded-lg px-3 py-2 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/15 transition-colors tabular-nums"
                    >
                  </div>
                  <div>
                    <label class="text-xs text-white/50 mb-1.5 block">Feedback para o candidato</label>
                    <textarea
                      v-model="gradeFeedback"
                      rows="4"
                      placeholder="Pontos fortes, pontos fracos, recomendações..."
                      class="w-full bg-white/[0.04] border border-white/[0.08] rounded-lg px-3 py-2 text-sm text-white placeholder-white/20 focus:outline-none focus:border-white/15 transition-colors resize-y"
                    />
                  </div>
                  <p
                    v-if="gradeError"
                    class="text-xs text-red-400"
                  >
                    {{ gradeError }}
                  </p>
                  <div class="flex items-center gap-3">
                    <button
                      class="px-5 py-2.5 rounded-lg bg-green-500/15 text-green-400 font-bold text-xs border border-green-500/20 hover:bg-green-500/25 transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                      :disabled="gradeLoading"
                      @click="gradeAttempt('passed')"
                    >
                      <UIcon
                        v-if="gradeLoading"
                        name="i-lucide-loader-2"
                        class="w-3.5 h-3.5 animate-spin"
                      />
                      <span v-else>Aprovar</span>
                    </button>
                    <button
                      class="px-5 py-2.5 rounded-lg bg-red-500/15 text-red-400 font-bold text-xs border border-red-500/20 hover:bg-red-500/25 transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                      :disabled="gradeLoading"
                      @click="gradeAttempt('failed')"
                    >
                      <UIcon
                        v-if="gradeLoading"
                        name="i-lucide-loader-2"
                        class="w-3.5 h-3.5 animate-spin"
                      />
                      <span v-else>Reprovar</span>
                    </button>
                    <button
                      class="px-4 py-2.5 rounded-lg text-white/40 font-bold text-xs hover:text-white/60 hover:bg-white/[0.05] transition-colors"
                      @click="closeDetail"
                    >
                      Cancelar
                    </button>
                  </div>
                </div>
              </div>

              <!-- Existing feedback (already graded) -->
              <div
                v-if="(selectedAttempt.status === 'passed' || selectedAttempt.status === 'failed') && selectedAttempt.instructor_feedback"
                class="pt-4 border-t border-white/[0.06]"
              >
                <p
                  class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-2"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Feedback enviado
                </p>
                <p class="text-xs text-white/45 leading-relaxed whitespace-pre-line">
                  {{ selectedAttempt.instructor_feedback }}
                </p>
              </div>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>
  </div>
</template>
