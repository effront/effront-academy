<script setup lang="ts">
definePageMeta({ middleware: 'auth' })
useHead({ title: 'Checkout - EWPT Voucher' })

const { isLoggedIn, user } = useAuth()
const { fetchVouchers } = useExamVoucher()
const { fetchCertification } = useCertification()
const { $api } = useApi()

const route = useRoute()
const promoFromQuery = (route.query.promo as string | undefined) ?? ''

const hasVoucher = ref(false)
const promoCode = ref(promoFromQuery)
const promoApplied = ref(promoFromQuery.toUpperCase() === 'MAX')
const promoError = ref('')
const processing = ref(false)
const promoEditing = ref(false)

const chargeData = ref<{
  txid: string
  status: string
  amount_cents: number
  qr_code: string
  qr_code_url: string
  expires_at: string
} | null>(null)

const paymentConfirmed = ref(false)
let pollInterval: ReturnType<typeof setInterval> | null = null

const cert = ref<Awaited<ReturnType<typeof fetchCertification>> | null>(null)

if (isLoggedIn.value) {
  const [vouchers, certification] = await Promise.all([
    fetchVouchers().catch(() => []),
    fetchCertification('ewpt').catch(() => null)
  ])
  hasVoucher.value = (vouchers ?? []).some((v: { available: boolean }) => v.available)
  cert.value = certification
}

const basePrice = computed(() => Number(cert.value?.voucher_price ?? 299))
const voucherTerms = computed(() =>
  `${cert.value?.voucher_max_attempts ?? 2} tentativas, validade ${cert.value?.voucher_validity_days ?? 365} dias`
)
const discountPct = 25
const discountAmount = computed(() => promoApplied.value ? Math.round(basePrice.value * discountPct / 100) : 0)
const finalPrice = computed(() => basePrice.value - discountAmount.value)

function formatBRL(value: number): string {
  return `R$ ${value.toLocaleString('pt-BR', { minimumFractionDigits: 2 })}`
}

function applyPromo() {
  promoError.value = ''
  if (promoCode.value.trim().toUpperCase() === 'MAX') {
    promoApplied.value = true
    promoEditing.value = false
  } else {
    promoError.value = 'Código promocional inválido'
  }
}

function clearPromo() {
  promoCode.value = ''
  promoApplied.value = false
  promoError.value = ''
}

function handlePurchase(): void {
  processing.value = true
  $api<{
    txid: string
    status: string
    amount_cents: number
    qr_code: string
    qr_code_url: string
    expires_at: string
  }>('/v1/voucher_orders', {
    method: 'POST',
    body: {
      voucher_order: {
        certification_slug: 'ewpt',
        promo_code: promoApplied.value ? promoCode.value : null
      }
    }
  })
    .then((result) => {
      chargeData.value = result
      startPolling(result.txid)
    })
    .catch(() => {
      promoError.value = 'Erro ao processar pagamento, tente novamente'
    })
    .finally(() => {
      processing.value = false
    })
}

function pollPaymentStatus(txid: string): Promise<void> {
  return $api<{ txid: string, status: string, paid_at: string | null }>(
    `/v1/voucher_orders/${txid}/status`
  )
    .then((result) => {
      if (result.status === 'paid') {
        paymentConfirmed.value = true
        if (pollInterval) clearInterval(pollInterval)
      }
    })
    .catch(() => {
      // silently retry no proximo tick
    })
}

function startPolling(txid: string) {
  pollInterval = setInterval(() => {
    void pollPaymentStatus(txid)
  }, 5000)
}

onUnmounted(() => {
  if (pollInterval) clearInterval(pollInterval)
})

const pixCopied = ref(false)
function copyPixCode() {
  if (!chargeData.value?.qr_code) return
  void navigator.clipboard.writeText(chargeData.value.qr_code)
  pixCopied.value = true
  setTimeout(() => {
    pixCopied.value = false
  }, 2000)
}
</script>

<template>
  <div class="min-h-screen bg-[#0a0a0a]">
    <!-- Already has voucher -->
    <div
      v-if="hasVoucher"
      class="flex items-center justify-center min-h-screen"
    >
      <div class="text-center py-20 px-6">
        <div class="w-16 h-16 rounded-full bg-green-500/10 flex items-center justify-center mx-auto mb-6">
          <UIcon
            name="i-lucide-check-circle"
            class="w-8 h-8 text-green-400"
          />
        </div>
        <h1
          class="text-2xl font-bold text-white mb-3"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Você já possui um voucher ativo
        </h1>
        <p class="text-white/40 mb-8">
          Acesse a página da certificação para iniciar o exame.
        </p>
        <NuxtLink
          to="/certificacoes/ewpt"
          class="inline-flex items-center gap-2 px-6 py-3 bg-white text-black text-sm font-semibold rounded-lg hover:bg-white/90 transition-colors"
        >
          Ir para EWPT
        </NuxtLink>
      </div>
    </div>

    <!-- Payment confirmed -->
    <div
      v-else-if="paymentConfirmed"
      class="flex items-center justify-center min-h-screen"
    >
      <div class="text-center py-20 px-6 max-w-lg">
        <div class="w-16 h-16 rounded-full bg-green-500/10 flex items-center justify-center mx-auto mb-6">
          <UIcon
            name="i-lucide-check-circle"
            class="w-8 h-8 text-green-400"
          />
        </div>
        <h1
          class="text-2xl font-bold text-white mb-3"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Pagamento confirmado
        </h1>
        <p class="text-white/40 mb-8">
          Seu voucher foi gerado automaticamente, acesse a página da certificação para iniciar o exame.
        </p>
        <NuxtLink
          to="/certificacoes/ewpt"
          class="inline-flex items-center gap-2 px-6 py-3 bg-white text-black text-sm font-semibold rounded-lg hover:bg-white/90 transition-colors"
        >
          Iniciar exame
        </NuxtLink>
      </div>
    </div>

    <!-- QR Code / Awaiting payment -->
    <div
      v-else-if="chargeData"
      class="min-h-screen grid grid-cols-1 lg:grid-cols-2"
    >
      <!-- Left: Payment info -->
      <div class="bg-[#0a0a0a] lg:border-r border-white/[0.06]">
        <div class="max-w-md ml-auto px-6 lg:px-12 py-12 lg:py-16">
          <NuxtLink
            to="/certificacoes/ewpt"
            class="inline-flex items-center gap-2 text-white/30 text-sm hover:text-white/50 transition-colors mb-10"
          >
            <UIcon
              name="i-lucide-arrow-left"
              class="w-4 h-4"
            />
          </NuxtLink>

          <p class="text-sm text-white/40">
            Pagar Effront Academy
          </p>
          <p
            class="text-4xl font-bold text-white mt-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            {{ formatBRL(chargeData.amount_cents / 100) }}
          </p>

          <div class="mt-10 pb-6 border-b border-white/[0.06]">
            <div class="flex items-start gap-4">
              <img
                src="/illustrations/Emblema Cibernético EWPT.webp"
                alt="EWPT"
                class="w-12 h-12 rounded-lg object-contain flex-shrink-0 bg-white/[0.04] p-1"
              >
              <div class="flex-1 min-w-0">
                <p class="text-sm font-medium text-white">
                  EWPT Exam Voucher
                </p>
                <p class="text-xs text-white/30 mt-0.5">
                  {{ voucherTerms }}
                </p>
              </div>
            </div>
          </div>

          <div class="py-4">
            <div class="flex items-center gap-2 text-sm">
              <div class="w-2 h-2 rounded-full bg-yellow-400 animate-pulse" />
              <span class="text-yellow-400">Aguardando pagamento...</span>
            </div>
            <p class="text-xs text-white/30 mt-2">
              Escaneie o QR Code ou copie o código PIX, o voucher será liberado automaticamente após a confirmação.
            </p>
          </div>
        </div>
      </div>

      <!-- Right: QR Code -->
      <div class="bg-[#111111]">
        <div class="max-w-md mr-auto px-6 lg:px-12 py-12 lg:py-16">
          <div class="hidden lg:block mb-10">
            <div class="h-5" />
          </div>

          <!-- QR Code image -->
          <div
            v-if="chargeData.qr_code_url"
            class="flex justify-center mb-8"
          >
            <div class="bg-white rounded-2xl p-4">
              <img
                :src="chargeData.qr_code_url"
                alt="QR Code PIX"
                class="w-48 h-48"
              >
            </div>
          </div>

          <!-- PIX Copy-paste -->
          <div class="mb-6">
            <p class="text-xs text-white/40 mb-2 uppercase tracking-wider">
              PIX Copia e Cola
            </p>
            <div class="relative">
              <div class="bg-black/40 border border-white/[0.08] rounded-xl p-4 pr-12 font-mono text-xs text-white/50 break-all max-h-24 overflow-y-auto">
                {{ chargeData.qr_code }}
              </div>
              <button
                class="absolute top-3 right-3 p-1.5 rounded-lg bg-white/[0.06] hover:bg-white/[0.12] transition-colors"
                @click="copyPixCode"
              >
                <UIcon
                  :name="pixCopied ? 'i-lucide-check' : 'i-lucide-copy'"
                  class="w-4 h-4"
                  :class="pixCopied ? 'text-green-400' : 'text-white/40'"
                />
              </button>
            </div>
          </div>

          <!-- Timer -->
          <div class="p-4 rounded-xl bg-white/[0.04] border border-white/[0.06]">
            <div class="flex items-center gap-3">
              <UIcon
                name="i-lucide-clock"
                class="w-5 h-5 text-white/30"
              />
              <div>
                <p class="text-sm text-white/60">
                  Expira em 1 hora
                </p>
                <p class="text-xs text-white/30">
                  Gere um novo QR Code caso expire
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Checkout: Stripe-style two-panel -->
    <div
      v-else
      class="min-h-screen grid grid-cols-1 lg:grid-cols-2"
    >
      <!-- Left Panel: Order summary -->
      <div class="bg-[#0a0a0a] lg:border-r border-white/[0.06]">
        <div class="max-w-md ml-auto px-6 lg:px-12 py-12 lg:py-16">
          <NuxtLink
            to="/certificacoes/ewpt"
            class="inline-flex items-center gap-2 text-white/30 text-sm hover:text-white/50 transition-colors mb-10"
          >
            <UIcon
              name="i-lucide-arrow-left"
              class="w-4 h-4"
            />
          </NuxtLink>

          <p class="text-sm text-white/40">
            Pagar Effront Academy
          </p>
          <p
            class="text-4xl font-bold text-white mt-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            {{ formatBRL(finalPrice) }}
          </p>

          <!-- Line item -->
          <div class="mt-10 pb-6 border-b border-white/[0.06]">
            <div class="flex items-start gap-4">
              <img
                src="/illustrations/Emblema Cibernético EWPT.webp"
                alt="EWPT"
                class="w-12 h-12 rounded-lg object-contain flex-shrink-0 bg-white/[0.04] p-1"
              >
              <div class="flex-1 min-w-0">
                <p class="text-sm font-medium text-white">
                  EWPT Exam Voucher
                </p>
                <p class="text-xs text-white/30 mt-0.5">
                  {{ voucherTerms }}
                </p>
              </div>
              <p class="text-sm text-white/60 flex-shrink-0">
                {{ formatBRL(basePrice) }}
              </p>
            </div>
          </div>

          <!-- Subtotal + promo + tax -->
          <div class="py-4 border-b border-white/[0.06] space-y-3">
            <div class="flex items-center justify-between">
              <span class="text-sm text-white/50">Subtotal</span>
              <span class="text-sm text-white/60">{{ formatBRL(basePrice) }}</span>
            </div>

            <div v-if="promoApplied">
              <div class="flex items-center justify-between">
                <div class="flex items-center gap-2">
                  <div class="flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-white/[0.06] border border-white/[0.1]">
                    <UIcon
                      name="i-lucide-tag"
                      class="w-3 h-3 text-white/50"
                    />
                    <span class="text-xs font-medium text-white/70">{{ promoCode.toUpperCase() }}</span>
                  </div>
                  <button
                    class="text-white/20 hover:text-white/50 transition-colors"
                    @click="clearPromo"
                  >
                    <UIcon
                      name="i-lucide-x"
                      class="w-3.5 h-3.5"
                    />
                  </button>
                </div>
                <span class="text-sm text-white/60">-{{ formatBRL(discountAmount) }}</span>
              </div>
              <p class="text-xs text-white/30 mt-1">
                {{ discountPct }}% de desconto
              </p>
            </div>
            <div v-else>
              <button
                v-if="!promoEditing"
                class="text-xs text-white/30 hover:text-white/50 transition-colors flex items-center gap-1"
                @click="promoEditing = true"
              >
                <UIcon
                  name="i-lucide-tag"
                  class="w-3 h-3"
                />
                Adicionar código promocional
              </button>
              <div
                v-else
                class="mt-1"
              >
                <div class="flex items-center gap-2">
                  <input
                    v-model="promoCode"
                    type="text"
                    placeholder="Código"
                    class="flex-1 px-3 py-2 bg-white/[0.04] border border-white/[0.1] rounded-lg text-sm text-white placeholder:text-white/20 focus:outline-none focus:border-white/20"
                    @keyup.enter="applyPromo"
                  >
                  <button
                    class="px-4 py-2 text-xs font-semibold text-white bg-white/[0.08] rounded-lg hover:bg-white/[0.12] transition-colors"
                    @click="applyPromo"
                  >
                    Aplicar
                  </button>
                </div>
                <p
                  v-if="promoError"
                  class="text-xs text-red-400 mt-2"
                >
                  {{ promoError }}
                </p>
              </div>
            </div>

            <div class="flex items-center justify-between">
              <span class="text-sm text-white/50">Imposto</span>
              <span class="text-sm text-white/60">R$ 0,00</span>
            </div>
          </div>

          <!-- Total -->
          <div class="py-4 flex items-center justify-between">
            <span class="text-sm font-semibold text-white">Total devido</span>
            <span class="text-sm font-bold text-white">{{ formatBRL(finalPrice) }}</span>
          </div>
        </div>
      </div>

      <!-- Right Panel: Payment -->
      <div class="bg-[#111111]">
        <div class="max-w-md mr-auto px-6 lg:px-12 py-12 lg:py-16">
          <div class="hidden lg:block mb-10">
            <div class="h-5" />
          </div>

          <!-- User info -->
          <div
            v-if="user"
            class="mb-8 p-4 rounded-xl bg-white/[0.04] border border-white/[0.06]"
          >
            <div class="flex items-center gap-3">
              <div class="w-10 h-10 rounded-full bg-white/[0.08] flex items-center justify-center">
                <UIcon
                  name="i-lucide-user"
                  class="w-5 h-5 text-white/40"
                />
              </div>
              <div>
                <p class="text-sm font-medium text-white">
                  {{ user.name }}
                </p>
                <p class="text-xs text-white/30">
                  {{ user.email }}
                </p>
              </div>
            </div>
          </div>

          <!-- Payment method: PIX -->
          <h3 class="text-sm font-medium text-white mb-4">
            Método de pagamento
          </h3>

          <div class="rounded-xl border-2 border-white/20 bg-white/[0.04] p-4 mb-3">
            <div class="flex items-center gap-3">
              <div class="w-5 h-5 rounded-full border-2 border-white flex items-center justify-center">
                <div class="w-2.5 h-2.5 rounded-full bg-white" />
              </div>
              <UIcon
                name="i-lucide-qr-code"
                class="w-5 h-5 text-white/50"
              />
              <div>
                <p class="text-sm font-medium text-white">
                  PIX
                </p>
                <p class="text-[10px] text-white/30">
                  Pagamento instantâneo via QR Code
                </p>
              </div>
            </div>
          </div>

          <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] p-4 mb-8 opacity-40 cursor-not-allowed">
            <div class="flex items-center gap-3">
              <div class="w-5 h-5 rounded-full border-2 border-white/20" />
              <UIcon
                name="i-lucide-credit-card"
                class="w-5 h-5 text-white/30"
              />
              <div>
                <p class="text-sm font-medium text-white/50">
                  Cartão de crédito
                </p>
                <p class="text-[10px] text-white/20">
                  Em breve
                </p>
              </div>
            </div>
          </div>

          <!-- Pay button -->
          <button
            :disabled="processing"
            class="w-full py-3.5 px-4 rounded-xl bg-white text-black text-sm font-bold transition-all duration-200 hover:bg-white/90 disabled:opacity-50 disabled:cursor-not-allowed"
            @click="handlePurchase"
          >
            <span v-if="processing">
              Gerando QR Code...
            </span>
            <span v-else>
              Pagar {{ formatBRL(finalPrice) }}
            </span>
          </button>

          <p class="mt-6 text-[10px] text-white/15 leading-relaxed text-center">
            Ao confirmar, você concorda com os Termos de Uso e Política de Privacidade da Effront Academy e autoriza o pagamento.
          </p>
        </div>
      </div>
    </div>
  </div>
</template>
