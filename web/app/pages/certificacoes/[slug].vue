<script setup lang="ts">
const route = useRoute()
const { isLoggedIn } = useAuth()
const { fetchCertification, checkEligibility } = useCertification()
const { fetchVouchers } = useExamVoucher()

const slug = route.params.slug as string

const { data: cert } = await useAsyncData(`cert-${slug}`, () =>
  fetchCertification(slug)
)

if (!cert.value) {
  throw createError({ statusCode: 404, message: 'Certificação não encontrada' })
}

useHead({ title: `${cert.value.abbreviation} - ${cert.value.title}` })

interface MissingLesson {
  lesson_id: string
  title: string
}

interface Eligibility {
  eligible: boolean
  percentage: number
  completed_count: number
  total_count: number
  missing_lessons: MissingLesson[]
}

interface ExamVoucher {
  hashid: string
  code: string
  status: string
  max_attempts: number
  attempts_used: number
  attempts_remaining: number
  available: boolean
  source: string
  purchased_at: string
  expires_at: string
  redeemed_at: string | null
  certification: { hashid: string, title: string, abbreviation: string }
}

const eligibility = ref<Eligibility | null>(null)
const vouchers = ref<ExamVoucher[]>([])
const loadingEligibility = ref(false)

if (isLoggedIn.value) {
  loadingEligibility.value = true
  try {
    const [eligData, voucherData] = await Promise.all([
      checkEligibility(slug).catch(() => null),
      fetchVouchers().catch(() => [])
    ])
    eligibility.value = eligData
    vouchers.value = (voucherData ?? []).filter(
      v => v.certification.abbreviation === cert.value?.abbreviation
    )
  } finally {
    loadingEligibility.value = false
  }
}

const progressPercentage = computed(() => eligibility.value?.percentage ?? 0)

const voucherStatusColor = new Map<string, string>([
  ['unused', 'text-green-400 bg-green-500/10 border-green-500/20'],
  ['active', 'text-blue-400 bg-blue-500/10 border-blue-500/20'],
  ['redeemed', 'text-yellow-400 bg-yellow-500/10 border-yellow-500/20'],
  ['exhausted', 'text-neutral-400 bg-neutral-500/10 border-neutral-500/20'],
  ['expired', 'text-red-400 bg-red-500/10 border-red-500/20']
])

function formatPrice(price: number | null | undefined) {
  if (price === null || price === undefined) return 'A definir'
  return new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' }).format(price)
}

const steps = [
  { num: '01', title: 'Complete a trilha', desc: 'Termine todos os módulos da trilha obrigatória com aprovação nos quizzes e labs.' },
  { num: '02', title: 'Adquira o voucher', desc: 'Com a trilha completa, adquira o voucher de exame na página de certificações.' },
  { num: '03', title: 'Realize o pentest', desc: 'Acesse o ambiente de exame via VPN, identifique e explore vulnerabilidades em aplicações reais.' },
  { num: '04', title: 'Envie o relatório', desc: 'Documente todas as descobertas em um relatório profissional com evidências, impacto e remediação.' },
  { num: '05', title: 'Receba o certificado', desc: 'Após avaliação, receba seu certificado digital verificável e o badge para seu perfil.' }
]
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Hero -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_60%_50%_at_50%_0%,rgba(255,255,255,0.03)_0%,transparent_70%)] pointer-events-none" />

      <div class="relative max-w-5xl mx-auto px-6 pt-10 pb-8">
        <!-- Breadcrumb -->
        <nav class="flex items-center gap-2 text-xs text-white/30 mb-8">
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
          <span class="text-white/50">{{ cert?.abbreviation }}</span>
        </nav>

        <div class="flex items-start gap-6 flex-wrap">
          <!-- Badge image -->
          <div
            v-if="cert?.badge_image_url"
            class="w-20 h-20 rounded-xl overflow-hidden shrink-0 border border-white/10"
          >
            <img
              :src="cert.badge_image_url"
              :alt="cert.abbreviation"
              class="w-full h-full object-cover"
            >
          </div>
          <div
            v-else
            class="w-20 h-20 rounded-xl shrink-0 border border-white/10 flex items-center justify-center bg-white/[0.03]"
          >
            <UIcon
              name="i-lucide-award"
              class="w-10 h-10 text-white/20"
            />
          </div>

          <!-- Title area -->
          <div class="flex-1 min-w-0">
            <div class="flex items-center gap-3 mb-2 flex-wrap">
              <span
                class="text-xs font-bold tracking-widest uppercase px-3 py-1 rounded-md bg-white/[0.06] text-white border border-white/[0.1]"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ cert?.abbreviation }}
              </span>
            </div>
            <h1
              class="text-3xl font-extrabold tracking-tight text-white mb-3"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ cert?.title }}
            </h1>
            <p
              v-if="cert?.description"
              class="text-sm text-white/45 leading-relaxed max-w-2xl whitespace-pre-line"
            >
              {{ cert.description }}
            </p>
          </div>
        </div>
      </div>
    </div>

    <!-- Content -->
    <div class="max-w-5xl mx-auto px-6 py-8">
      <div class="grid lg:grid-cols-3 gap-8">
        <!-- Main content (2/3) -->
        <div class="lg:col-span-2 space-y-10">
          <!-- Stats grid -->
          <div>
            <h2
              class="text-lg font-bold text-white mb-4"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Detalhes do exame
            </h2>
            <div class="grid grid-cols-2 sm:grid-cols-3 gap-3">
              <div
                class="rounded-xl p-4"
                style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
              >
                <p
                  class="text-[10px] text-white/35 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Duração do lab
                </p>
                <p
                  class="text-lg font-bold text-white"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ cert?.exam_duration_days }} dias
                </p>
              </div>
              <div
                class="rounded-xl p-4"
                style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
              >
                <p
                  class="text-[10px] text-white/35 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Prazo do relatório
                </p>
                <p
                  class="text-lg font-bold text-white"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ cert?.report_deadline_days }} dias
                </p>
              </div>
              <div
                class="rounded-xl p-4"
                style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
              >
                <p
                  class="text-[10px] text-white/35 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Nota mínima
                </p>
                <p
                  class="text-lg font-bold text-white"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ cert?.passing_score }}%
                </p>
              </div>
              <div
                v-if="cert?.voucher_price !== null"
                class="rounded-xl p-4"
                style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
              >
                <p
                  class="text-[10px] text-white/35 uppercase tracking-wider mb-1"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  Preço do voucher
                </p>
                <p
                  class="text-lg font-bold text-white"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ formatPrice(cert?.voucher_price ?? null) }}
                </p>
              </div>
            </div>
          </div>

          <!-- Exam flow steps -->
          <div>
            <h2
              class="text-lg font-bold text-white mb-4"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Como funciona
            </h2>
            <div class="grid grid-cols-1 sm:grid-cols-5 gap-3">
              <div
                v-for="s in steps"
                :key="s.num"
                class="rounded-xl p-4"
                style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015); border: 1px solid rgba(255,255,255,0.06);"
              >
                <span
                  class="text-xs font-bold text-white/25 tracking-widest"
                  style="font-family: 'JetBrains Mono', monospace;"
                >{{ s.num }}</span>
                <h3
                  class="mt-2 text-sm font-bold text-white"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ s.title }}
                </h3>
                <p class="mt-1.5 text-[11px] text-white/35 leading-relaxed">
                  {{ s.desc }}
                </p>
              </div>
            </div>
          </div>

          <!-- Missing lessons (not eligible) -->
          <div
            v-if="isLoggedIn && eligibility && !eligibility.eligible && eligibility.missing_lessons.length"
            class="rounded-xl border border-yellow-500/20 bg-yellow-500/5 p-5"
          >
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-alert-triangle"
                class="w-4 h-4 text-yellow-400"
              />
              <h3 class="text-sm font-bold text-yellow-400">
                Aulas pendentes para elegibilidade
              </h3>
            </div>
            <p class="text-xs text-white/40 mb-3">
              Complete as aulas abaixo na trilha obrigatória para desbloquear o exame.
            </p>
            <div class="space-y-1.5">
              <NuxtLink
                v-for="lesson in eligibility.missing_lessons.slice(0, 10)"
                :key="lesson.lesson_id"
                :to="`/aulas/${lesson.lesson_id}`"
                class="flex items-center gap-3 px-3 py-2 rounded-lg bg-white/[0.02] border border-white/[0.04] hover:border-white/[0.1] transition-colors"
              >
                <UIcon
                  name="i-lucide-circle-dot"
                  class="w-3.5 h-3.5 text-yellow-400/50 shrink-0"
                />
                <span class="text-xs text-white/60 truncate">{{ lesson.title }}</span>
              </NuxtLink>
              <p
                v-if="eligibility.missing_lessons.length > 10"
                class="text-[10px] text-white/25 pl-3 pt-1"
              >
                + {{ eligibility.missing_lessons.length - 10 }} aulas restantes
              </p>
            </div>
          </div>

          <!-- Vouchers (eligible) -->
          <div
            v-if="isLoggedIn && vouchers.length"
            class="privacy-sensitive"
          >
            <h2
              class="text-lg font-bold text-white mb-4"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Seus vouchers
            </h2>
            <div class="space-y-3">
              <div
                v-for="v in vouchers"
                :key="v.hashid"
                class="rounded-xl p-5"
                style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
              >
                <div class="flex items-center justify-between mb-3">
                  <span
                    class="text-sm font-bold text-white font-mono tracking-wider"
                    style="font-family: 'JetBrains Mono', monospace;"
                  >
                    {{ v.code }}
                  </span>
                  <span
                    class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-full border"
                    :class="voucherStatusColor.get(v.status) ?? 'text-white/45 bg-white/5 border-white/10'"
                  >
                    {{ v.status }}
                  </span>
                </div>
                <div
                  class="flex items-center gap-5 flex-wrap text-[11px] text-white/35"
                  style="font-family: 'JetBrains Mono', monospace;"
                >
                  <span>{{ v.attempts_used }}/{{ v.max_attempts }} tentativas</span>
                  <span v-if="v.expires_at">Expira: {{ new Date(v.expires_at).toLocaleDateString('pt-BR') }}</span>
                  <span
                    v-if="v.available"
                    class="text-green-400"
                  >Disponível</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Sidebar (1/3) -->
        <div class="space-y-5">
          <!-- Eligibility card -->
          <div
            v-if="isLoggedIn && eligibility"
            class="relative overflow-hidden p-6 rounded-xl text-center privacy-sensitive"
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
                  :stroke="eligibility.eligible ? '#22c55e' : '#eab308'"
                  stroke-width="2.5"
                  :stroke-dasharray="`${progressPercentage}, 100`"
                  stroke-linecap="round"
                  class="transition-all duration-700"
                />
              </svg>
              <div class="absolute inset-0 flex flex-col items-center justify-center">
                <span class="text-2xl font-extrabold text-white tabular-nums">{{ progressPercentage }}%</span>
                <span class="text-[9px] text-white/25 uppercase tracking-wider mt-0.5">progresso</span>
              </div>
            </div>
            <p class="text-xs text-white/30 tabular-nums">
              {{ eligibility.completed_count }} de {{ eligibility.total_count }} aulas
            </p>

            <!-- Eligible badge -->
            <div
              v-if="eligibility.eligible"
              class="mt-4 flex items-center justify-center gap-2"
            >
              <div class="w-2 h-2 rounded-full bg-green-400" />
              <span class="text-sm font-bold text-green-400">Elegível para o exame</span>
            </div>
            <div
              v-else
              class="mt-4"
            >
              <div class="flex items-center justify-center gap-2">
                <UIcon
                  name="i-lucide-lock"
                  class="w-3.5 h-3.5 text-white/20"
                />
                <span class="text-xs text-white/40">Complete a trilha primeiro</span>
              </div>
            </div>
          </div>

          <!-- Loading state -->
          <div
            v-else-if="isLoggedIn && loadingEligibility"
            class="p-6 rounded-xl text-center"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <UIcon
              name="i-lucide-loader-2"
              class="w-6 h-6 animate-spin text-white/20 mx-auto mb-2"
            />
            <p class="text-xs text-white/30">
              Verificando elegibilidade...
            </p>
          </div>

          <!-- Not logged in CTA -->
          <div
            v-if="!isLoggedIn"
            class="relative overflow-hidden p-5 rounded-xl"
            style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.02)); border: 1px solid rgba(255,255,255,0.08);"
          >
            <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-white/25 via-white/10 to-transparent" />
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-user-plus"
                class="w-4 h-4 text-white/25"
              />
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/35">
                Comece agora
              </p>
            </div>
            <p class="text-sm text-white/50 mb-4">
              Crie uma conta para acompanhar seu progresso e desbloquear o exame de certificação.
            </p>
            <NuxtLink
              to="/register"
              class="w-full flex items-center justify-center gap-2 px-4 py-3 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)]"
            >
              Criar conta
            </NuxtLink>
          </div>

          <!-- Required path card -->
          <div
            v-if="cert?.required_path"
            class="p-5 ef-card ef-card-line"
          >
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-route"
                class="w-4 h-4 text-white/25"
              />
              <p class="text-[10px] font-bold tracking-widest uppercase text-white/35">
                Trilha obrigatória
              </p>
            </div>
            <NuxtLink
              :to="`/trilhas/${cert.required_path.slug}`"
              class="block group"
            >
              <p class="text-sm font-bold text-white mb-3 group-hover:text-white/80 transition-colors">
                {{ cert.required_path.title }}
              </p>
              <button class="w-full flex items-center justify-center gap-2 px-4 py-3 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)] hover:-translate-y-0.5">
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3.5 h-3.5"
                />
                Ver trilha
              </button>
            </NuxtLink>
          </div>

          <!-- Info card -->
          <div class="p-5 ef-card ef-card-line">
            <p class="text-[10px] font-bold tracking-widest uppercase text-white/35 mb-4">
              Detalhes
            </p>
            <div class="space-y-3">
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-clock"
                    class="w-3.5 h-3.5"
                  />
                  Duração do lab
                </span>
                <span class="text-xs font-bold text-white tabular-nums">{{ cert?.exam_duration_days }} dias</span>
              </div>
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-file-text"
                    class="w-3.5 h-3.5"
                  />
                  Prazo do relatório
                </span>
                <span class="text-xs font-bold text-white tabular-nums">{{ cert?.report_deadline_days }} dias</span>
              </div>
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-target"
                    class="w-3.5 h-3.5"
                  />
                  Nota mínima
                </span>
                <span class="text-xs font-bold text-white tabular-nums">{{ cert?.passing_score }}%</span>
              </div>
              <div
                v-if="cert?.voucher_price !== null"
                class="flex items-center justify-between"
              >
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-credit-card"
                    class="w-3.5 h-3.5"
                  />
                  Preço
                </span>
                <span class="text-xs font-bold text-white">{{ formatPrice(cert?.voucher_price ?? null) }}</span>
              </div>
              <div class="flex items-center justify-between">
                <span class="text-xs text-white/30 flex items-center gap-2">
                  <UIcon
                    name="i-lucide-infinity"
                    class="w-3.5 h-3.5"
                  />
                  Validade
                </span>
                <span class="text-xs font-bold text-green-400">Sem expiração</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
