<script setup lang="ts">
import { navigateTo, useHead } from '#app'
import { useToast } from '#imports'
import { computed, ref } from 'vue'
import { useExam, type ExamAttempt } from '~/composables/useExam'

useHead({ title: 'ECWP - Effront Certified Web Pentester' })

const { isLoggedIn, user } = useAuth()
const { checkEligibility } = useCertification()
const { fetchVouchers } = useExamVoucher()
const { fetchCurrent, fetchHistory, startExam } = useExam()
const toast = useToast()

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
  certified: boolean
  certificate_code: string | null
}

interface ExamVoucher {
  hashid: string
  code: string
  status: string
  max_attempts: number
  attempts_used: number
  attempts_remaining: number
  available: boolean
  expires_at: string
}

const eligibility = ref<Eligibility | null>(null)
const vouchers = ref<ExamVoucher[]>([])
const activeAttempt = ref<ExamAttempt | null>(null)
const hasHistory = ref(false)

if (isLoggedIn.value) {
  const [eligData, voucherData, currentData, historyData] = await Promise.all([
    checkEligibility('ecwp').catch(() => null),
    fetchVouchers().catch(() => []),
    fetchCurrent().catch(() => null),
    fetchHistory().catch(() => [])
  ])
  eligibility.value = eligData
  vouchers.value = (voucherData ?? []).filter(
    (v: ExamVoucher) => v.status !== 'revoked'
  )
  activeAttempt.value = currentData
  hasHistory.value = (historyData ?? []).length > 0
}

const progressPct = computed(() => eligibility.value?.percentage ?? 0)
const availableVoucher = computed(() => vouchers.value.find(v => v.available))
const isCertified = computed(() => eligibility.value?.certified ?? false)

const statusLabel = computed(() => {
  if (isCertified.value) return 'Certificado'
  if (eligibility.value?.eligible) return 'Elegível para o exame'
  return 'Trilha em andamento'
})

// "Iniciar exame" precisa consumir o voucher e criar o attempt ANTES de ir pro
// painel: o painel so busca um attempt ativo e, sem ele, volta pra ca.
const starting = ref(false)
function handleStartExam(): void {
  const voucher = availableVoucher.value
  if (!voucher || starting.value) return
  starting.value = true
  startExam(voucher.code)
    .then(() => navigateTo('/certificacoes/ecwp/exam'))
    .catch(() => {
      toast.add({ title: 'Não foi possível iniciar o exame', color: 'error' })
      starting.value = false
    })
}

const isMaxPlan = computed(() => user.value?.tier === 'complete')
const promoCode = ref(isMaxPlan.value ? 'MAX' : '')
const promoApplied = ref(isMaxPlan.value)
const basePrice = 299
const discountedPrice = computed(() => promoApplied.value ? Math.round(basePrice * 0.75) : basePrice)
const savings = computed(() => basePrice - discountedPrice.value)

const checkoutUrl = computed(() => {
  const base = '/certificacoes/ecwp/checkout'
  return promoApplied.value ? `${base}?promo=${promoCode.value.trim()}` : base
})
const checkoutUrlAuth = computed(() => {
  return isLoggedIn.value ? checkoutUrl.value : `/login?redirect=${encodeURIComponent(checkoutUrl.value)}`
})

function applyPromo() {
  if (promoCode.value.trim().toUpperCase() === 'MAX') {
    promoApplied.value = true
  }
}
function clearPromo() {
  promoCode.value = ''
  promoApplied.value = false
}

const modules = [
  { title: 'Reconhecimento e enumeração web', difficulty: 'Fácil', topics: ['Subdomain enum', 'Directory bruteforce', 'Tech fingerprinting', 'Google dorking'] },
  { title: 'Vulnerabilidades de injeção', difficulty: 'Médio', topics: ['SQL Injection', 'NoSQL Injection', 'Command Injection', 'SSTI'] },
  { title: 'Cross-Site Scripting (XSS)', difficulty: 'Médio', topics: ['Reflected XSS', 'Stored XSS', 'DOM XSS', 'CSP bypass'] },
  { title: 'Autenticação e controle de acesso', difficulty: 'Médio', topics: ['Auth bypass', 'IDOR', 'Privilege escalation', 'JWT attacks'] },
  { title: 'Falhas de lógica e upload', difficulty: 'Médio', topics: ['Business logic flaws', 'File upload bypass', 'Race conditions', 'SSRF'] },
  { title: 'Exploração avançada', difficulty: 'Difícil', topics: ['Deserialization', 'XXE', 'Prototype pollution', 'WebSocket attacks'] },
  { title: 'Pós-exploração e relatório', difficulty: 'Difícil', topics: ['Pivoting', 'Data exfiltration', 'Report writing', 'CVSS scoring'] }
]

const examDetails = [
  { label: 'Duração do lab', value: '7 dias' },
  { label: 'Prazo do relatório', value: '7 dias após o lab' },
  { label: 'Tentativas por voucher', value: '2' },
  { label: 'Retake', value: 'Após 14 dias' },
  { label: 'Resultado', value: 'Até 20 dias úteis' },
  { label: 'Validade', value: 'Sem expiração' }
]

const steps = [
  { num: '01', title: 'Complete a trilha', desc: 'Termine todos os módulos da trilha Web Penetration Testing com aprovação nos quizzes e labs.' },
  { num: '02', title: 'Adquira o voucher', desc: 'Com a trilha completa, adquira o voucher de exame na página de certificações.' },
  { num: '03', title: 'Realize o pentest', desc: 'Acesse o ambiente de exame via VPN, identifique e explore vulnerabilidades em aplicações web reais.' },
  { num: '04', title: 'Envie o relatório', desc: 'Documente todas as descobertas em um relatório profissional com evidências, impacto e remediação.' },
  { num: '05', title: 'Receba o certificado', desc: 'Após avaliação, receba seu certificado digital ECWP verificável e o badge para seu perfil.' }
]

const faq = [
  { q: 'Preciso terminar a trilha antes de fazer o exame?', a: 'Sim, é necessário completar todos os módulos da trilha Web Penetration Testing com aprovação antes de poder agendar o exame.' },
  { q: 'Como funciona o ambiente de exame?', a: 'Você recebe acesso VPN a um ambiente com aplicações web reais contendo vulnerabilidades, semelhante a um engajamento profissional de pentest.' },
  { q: 'O que o relatório deve conter?', a: 'Um relatório profissional com sumário executivo, metodologia, cada vulnerabilidade encontrada com evidências (screenshots, payloads), classificação de severidade (CVSS), impacto e recomendações de remediação.' },
  { q: 'O certificado expira?', a: 'Não, o certificado ECWP não possui data de expiração.' },
  { q: 'Posso usar minhas próprias ferramentas?', a: 'Sim, você pode conectar seu ambiente via VPN e usar qualquer ferramenta, ou utilizar o lab no navegador com ferramentas pré-instaladas.' },
  { q: 'O que acontece se eu reprovar?', a: 'Cada voucher dá direito a 2 tentativas, a segunda tentativa pode ser iniciada após 14 dias da primeira.' }
]

const openFaq = ref<number | null>(null)

function toggleFaq(i: number) {
  openFaq.value = openFaq.value === i ? null : i
}

function difficultyColor(d: string) {
  if (d === 'Fácil') return 'text-emerald-400 bg-emerald-400/10 border-emerald-400/20'
  if (d === 'Difícil') return 'text-red-400 bg-red-400/10 border-red-400/20'
  return 'text-amber-400 bg-amber-400/10 border-amber-400/20'
}
</script>

<template>
  <div class="cert-page">
    <!-- ==================== HERO ==================== -->
    <section class="pt-16 pb-20 px-6 relative overflow-hidden">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_60%_50%_at_50%_0%,rgba(255,255,255,0.03)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-5xl mx-auto flex flex-col lg:flex-row items-center gap-10 lg:gap-16">
        <div class="flex-1 min-w-0">
          <div
            class="text-xs font-bold tracking-widest uppercase text-white/50 mb-4"
            style="font-family: 'JetBrains Mono', monospace; letter-spacing: 0.08em;"
          >
            Certificação oficial
          </div>
          <h1
            class="text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight text-white leading-[1.08]"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Effront Certified Web Pentester
          </h1>
          <p class="mt-5 text-white/40 text-lg leading-relaxed">
            Prove que você consegue identificar, explorar e documentar vulnerabilidades em aplicações web reais, com um exame prático que simula um engajamento profissional de pentest.
          </p>

          <!-- Eligibility status (logged in) -->
          <div
            v-if="isLoggedIn && eligibility"
            class="mt-8 privacy-sensitive"
          >
            <div class="flex items-center gap-4 flex-wrap">
              <!-- Progress -->
              <div class="flex items-center gap-3">
                <div class="w-10 h-10 relative">
                  <svg
                    viewBox="0 0 36 36"
                    class="w-10 h-10 -rotate-90"
                  >
                    <circle
                      cx="18"
                      cy="18"
                      r="15"
                      fill="none"
                      stroke="rgba(255,255,255,0.06)"
                      stroke-width="3"
                    />
                    <circle
                      cx="18"
                      cy="18"
                      r="15"
                      fill="none"
                      :stroke="(eligibility.eligible || isCertified) ? '#22c55e' : '#eab308'"
                      stroke-width="3"
                      :stroke-dasharray="`${progressPct * 0.9425}, 94.25`"
                      stroke-linecap="round"
                      class="transition-all duration-700"
                    />
                  </svg>
                  <span class="absolute inset-0 flex items-center justify-center text-[10px] font-bold text-white tabular-nums">{{ progressPct }}%</span>
                </div>
                <div>
                  <p class="text-xs font-bold text-white">
                    {{ statusLabel }}
                  </p>
                  <p class="text-[10px] text-white/30">
                    {{ eligibility.completed_count }} de {{ eligibility.total_count }} aulas concluídas
                  </p>
                </div>
              </div>

              <!-- Voucher status -->
              <div
                v-if="vouchers.length && !isCertified"
                class="flex items-center gap-2 px-3 py-1.5 rounded-lg bg-white/[0.04] border border-white/[0.08]"
              >
                <UIcon
                  name="i-lucide-ticket"
                  class="w-3.5 h-3.5 text-white/30"
                />
                <span class="text-xs text-white/50">
                  {{ vouchers.filter(v => v.available).length }} voucher{{ vouchers.filter(v => v.available).length !== 1 ? 's' : '' }} disponível{{ vouchers.filter(v => v.available).length !== 1 ? 'is' : '' }}
                </span>
              </div>

              <!-- Already certified -->
              <NuxtLink
                v-if="isCertified && eligibility.certificate_code"
                :to="`/certificados/${eligibility.certificate_code}`"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-emerald-500/15 text-emerald-300 font-bold text-xs border border-emerald-500/25 transition-all duration-300 hover:bg-emerald-500/25"
              >
                <UIcon
                  name="i-lucide-badge-check"
                  class="w-3.5 h-3.5"
                />
                Ver certificado
              </NuxtLink>
              <!-- Active exam CTA -->
              <NuxtLink
                v-else-if="activeAttempt"
                to="/certificacoes/ecwp/exam"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)]"
              >
                <UIcon
                  name="i-lucide-play"
                  class="w-3.5 h-3.5"
                />
                Ir para o exame
              </NuxtLink>
              <!-- Eligible with voucher -->
              <button
                v-else-if="eligibility.eligible && availableVoucher"
                type="button"
                :disabled="starting"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)] disabled:opacity-60 disabled:cursor-not-allowed"
                @click="handleStartExam"
              >
                <UIcon
                  :name="starting ? 'i-lucide-loader-2' : 'i-lucide-play'"
                  class="w-3.5 h-3.5"
                  :class="{ 'animate-spin': starting }"
                />
                {{ starting ? 'Iniciando...' : 'Iniciar exame' }}
              </button>
              <!-- Eligible but no voucher -->
              <NuxtLink
                v-else-if="eligibility.eligible"
                :to="checkoutUrl"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)]"
              >
                <UIcon
                  name="i-lucide-ticket"
                  class="w-3.5 h-3.5"
                />
                Comprar voucher
              </NuxtLink>
              <!-- Not eligible -->
              <NuxtLink
                v-else
                to="/trilhas/pentest-web"
                class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white/[0.06] text-white font-bold text-xs border border-white/[0.1] transition-all duration-300 hover:bg-white/[0.1]"
              >
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3.5 h-3.5"
                />
                Continuar trilha
              </NuxtLink>
              <!-- History link -->
              <NuxtLink
                v-if="hasHistory"
                to="/certificacoes/ecwp/historico"
                class="inline-flex items-center gap-2 px-4 py-2 rounded-lg text-white/50 text-xs font-medium hover:text-white/70 transition-colors"
              >
                <UIcon
                  name="i-lucide-history"
                  class="w-3.5 h-3.5"
                />
                Ver histórico
              </NuxtLink>
            </div>
          </div>

          <!-- Not logged in -->
          <div
            v-else-if="!isLoggedIn"
            class="mt-8 flex items-center gap-4 flex-wrap"
          >
            <NuxtLink
              to="/register"
              class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white text-black font-bold text-xs transition-all duration-300 hover:bg-white/90 hover:shadow-[0_0_20px_rgba(255,255,255,0.12)]"
            >
              Criar conta
            </NuxtLink>
            <NuxtLink
              to="/login?redirect=/certificacoes/ecwp"
              class="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-white/[0.06] text-white font-bold text-xs border border-white/[0.1] transition-all duration-300 hover:bg-white/[0.1]"
            >
              Fazer login
            </NuxtLink>
          </div>
        </div>
        <div class="flex-1 min-w-0 flex justify-center lg:justify-end">
          <img
            src="/illustrations/ECWP.webp"
            alt="ECWP - Effront Certified Web Pentester"
            class="w-full rounded-xl"
          >
        </div>
      </div>
    </section>

    <!-- ==================== PRICE BAR ==================== -->
    <section class="px-6 -mt-4 mb-4 relative z-10">
      <div class="max-w-5xl mx-auto">
        <div class="rounded-xl bg-white/[0.04] border border-white/[0.08] px-6 py-4 flex flex-wrap items-center gap-6 sm:gap-8">
          <div>
            <p class="text-[10px] text-white/30 uppercase tracking-wider">
              Duração
            </p>
            <p class="text-sm text-white mt-0.5 flex items-center gap-1.5">
              <UIcon
                name="i-lucide-clock"
                class="w-3.5 h-3.5 text-white/40"
              />
              7 dias
            </p>
          </div>
          <div>
            <p class="text-[10px] text-white/30 uppercase tracking-wider">
              Formato
            </p>
            <p class="text-sm text-white mt-0.5 flex items-center gap-1.5">
              <UIcon
                name="i-lucide-monitor"
                class="w-3.5 h-3.5 text-white/40"
              />
              Online, a qualquer hora
            </p>
          </div>
          <div>
            <p class="text-[10px] text-white/30 uppercase tracking-wider mb-1.5">
              Código promocional
            </p>
            <div
              v-if="promoApplied"
              class="flex items-center gap-2"
            >
              <div class="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-green-500/10 border border-green-500/20">
                <UIcon
                  name="i-lucide-tag"
                  class="w-3 h-3 text-green-400"
                />
                <span class="text-xs text-green-400 font-medium">{{ promoCode.toUpperCase() }}</span>
              </div>
              <button
                class="text-white/30 hover:text-white/60 transition-colors"
                @click="clearPromo"
              >
                <UIcon
                  name="i-lucide-x"
                  class="w-3.5 h-3.5"
                />
              </button>
            </div>
            <div
              v-else
              class="flex items-center gap-1.5"
            >
              <input
                v-model="promoCode"
                type="text"
                placeholder="Insira o código"
                class="w-32 px-3 py-1.5 bg-white/[0.04] border border-white/[0.1] rounded-lg text-xs text-white placeholder:text-white/20 focus:outline-none focus:border-white/20"
                @keyup.enter="applyPromo"
              >
            </div>
            <p
              v-if="promoApplied"
              class="text-[10px] text-green-400 mt-1"
            >
              Você economiza R$ {{ savings }},00
            </p>
          </div>
          <div class="ml-auto text-right">
            <p class="text-[10px] text-white/30 uppercase tracking-wider">
              {{ promoApplied ? 'Preço com desconto' : 'Preço' }}
            </p>
            <div class="flex items-baseline gap-2 justify-end">
              <p class="text-lg font-bold text-white">
                R$ {{ discountedPrice }},00
              </p>
              <p
                v-if="promoApplied"
                class="text-xs text-white/30 line-through"
              >
                R$ {{ basePrice }},00
              </p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== OVERVIEW ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-12 lg:gap-16">
        <div>
          <h2
            class="text-2xl sm:text-3xl font-extrabold text-white leading-tight"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            O que é a ECWP
          </h2>
          <p class="mt-5 text-white/40 leading-relaxed">
            A ECWP é uma certificação hands-on que avalia sua capacidade de conduzir um teste de penetração web completo, da fase de reconhecimento até a entrega de um relatório profissional com classificação de severidade, evidências e recomendações.
          </p>
          <p class="mt-4 text-white/40 leading-relaxed">
            Diferente de exames de múltipla escolha, o candidato recebe acesso a aplicações web reais com vulnerabilidades e precisa demonstrar habilidade técnica e capacidade de comunicação profissional.
          </p>
        </div>
        <div>
          <h3
            class="text-lg font-bold text-white mb-4"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Para quem é
          </h3>
          <ul class="space-y-3">
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Estudantes que completaram a trilha de Web Penetration Testing
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Profissionais de segurança buscando validar habilidades em pentest web
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Bug hunters que querem formalizar conhecimento com uma certificação prática
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Desenvolvedores que querem entender segurança ofensiva para escrever código mais seguro
            </li>
          </ul>

          <h3
            class="text-lg font-bold text-white mt-8 mb-4"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Pré-requisitos
          </h3>
          <ul class="space-y-3">
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Fundamentos de redes (TCP/IP, HTTP, DNS)
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Familiaridade com Linux e linha de comando
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Conhecimento básico de HTML, JavaScript e SQL
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Uso de ferramentas como Burp Suite, Nmap, ffuf
            </li>
          </ul>
        </div>
      </div>
    </section>

    <!-- ==================== EXAM PROCESS ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-12"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Como funciona
        </h2>

        <div class="grid grid-cols-1 sm:grid-cols-5 gap-4">
          <div
            v-for="s in steps"
            :key="s.num"
            class="rounded-xl p-5"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <span
              class="text-xs font-bold text-white/25 tracking-widest"
              style="font-family: 'JetBrains Mono', monospace;"
            >{{ s.num }}</span>
            <h3
              class="mt-3 text-sm font-bold text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ s.title }}
            </h3>
            <p class="mt-2 text-xs text-white/35 leading-relaxed">
              {{ s.desc }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== SYLLABUS ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-4"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Conteúdo avaliado
        </h2>
        <p class="text-white/40 mb-10 max-w-2xl">
          O exame cobre os tópicos abaixo, todos presentes na trilha de Web Penetration Testing.
        </p>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div
            v-for="mod in modules"
            :key="mod.title"
            class="rounded-xl border border-white/[0.06] p-6 hover:border-white/[0.12] transition-colors"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <div class="flex items-center justify-between gap-3 mb-3">
              <h3
                class="text-base font-bold text-white tracking-tight"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ mod.title }}
              </h3>
              <span
                class="shrink-0 text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-full border"
                :class="difficultyColor(mod.difficulty)"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ mod.difficulty }}
              </span>
            </div>
            <div class="flex flex-wrap gap-1.5">
              <span
                v-for="t in mod.topics"
                :key="t"
                class="text-[11px] text-white/35 bg-white/[0.04] rounded px-2 py-0.5"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ t }}
              </span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== EXAM DETAILS ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-10"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Detalhes do exame
        </h2>

        <div class="grid grid-cols-2 sm:grid-cols-3 gap-4">
          <div
            v-for="d in examDetails"
            :key="d.label"
            class="rounded-xl p-5"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <p
              class="text-xs text-white/35 uppercase tracking-wider mb-2"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              {{ d.label }}
            </p>
            <p
              class="text-xl font-bold text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ d.value }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== FAQ ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-3xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-10"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Perguntas frequentes
        </h2>

        <div class="space-y-2">
          <div
            v-for="(item, i) in faq"
            :key="i"
            class="rounded-xl border border-white/[0.06] overflow-hidden"
            style="background: rgba(255,255,255,0.015);"
          >
            <button
              class="w-full flex items-center justify-between gap-4 px-6 py-4 text-left"
              @click="toggleFaq(i)"
            >
              <span class="text-sm font-semibold text-white">{{ item.q }}</span>
              <UIcon
                :name="openFaq === i ? 'i-lucide-chevron-up' : 'i-lucide-chevron-down'"
                class="w-4 h-4 text-white/30 shrink-0"
              />
            </button>
            <div
              v-if="openFaq === i"
              class="px-6 pb-5"
            >
              <p class="text-sm text-white/40 leading-relaxed">
                {{ item.a }}
              </p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== CTA ==================== -->
    <section
      class="py-20 px-6 border-t border-white/[0.08] text-center"
      style="background: radial-gradient(ellipse 80% 65% at 50% 100%, rgba(255,255,255,0.03) 0%, transparent 70%);"
    >
      <div class="max-w-2xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Pronto para a certificação?
        </h2>
        <p class="mt-4 text-white/40 leading-relaxed">
          Complete a trilha de Web Penetration Testing, adquira o voucher e comprove suas habilidades no exame prático ECWP.
        </p>
        <div class="mt-8 flex items-center justify-center gap-4 flex-wrap">
          <NuxtLink
            :to="checkoutUrlAuth"
            class="inline-flex items-center justify-center gap-2 px-6 py-3 bg-white text-black text-sm font-semibold rounded-md hover:bg-white/90 transition-colors"
          >
            <UIcon
              name="i-lucide-ticket"
              class="w-4 h-4"
            />
            Comprar voucher - R$ {{ discountedPrice }}
          </NuxtLink>
          <NuxtLink
            :to="isLoggedIn ? '/trilhas/pentest-web' : '/trilhas'"
            class="inline-flex items-center justify-center gap-2 px-6 py-3 text-white/50 text-sm font-medium hover:text-white/70 transition-colors"
          >
            <UIcon
              name="i-lucide-route"
              class="w-4 h-4"
            />
            Ver trilha preparatória
          </NuxtLink>
        </div>
      </div>
    </section>
  </div>
</template>
