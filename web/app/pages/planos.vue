<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { user } = useAuth()
const { $api } = useApi()

interface SubscriptionData {
  tier: string
  entitlement: {
    id: string
    tier: string
    starts_at: string
    expires_at: string | null
    source: string
    active: boolean
  } | null
}

const subscription = ref<SubscriptionData | null>(null)
const loading = ref(true)

const currentTier = computed(() => subscription.value?.tier ?? user.value?.tier ?? 'free')

onMounted(async () => {
  try {
    subscription.value = await $api<SubscriptionData>('/v1/subscription')
  } catch {
    subscription.value = null
  } finally {
    loading.value = false
  }
})

interface PlanFeature {
  text: string
  included: boolean
}

interface Plan {
  key: string
  name: string
  description: string
  price: string | null
  period: string
  highlight: boolean
  badge: string | null
  features: PlanFeature[]
}

const plans: Plan[] = [
  {
    key: 'free',
    name: 'Gratuito',
    description: 'Comece sua jornada em cibersegurança sem custo',
    price: 'R$ 0',
    period: 'para sempre',
    highlight: false,
    badge: null,
    features: [
      { text: 'Trilhas introdutórias', included: true },
      { text: 'Labs básicos (limite diário)', included: true },
      { text: 'Certificados de trilha', included: true },
      { text: 'Ranking e XP', included: true },
      { text: 'Labs ilimitados', included: false },
      { text: 'Máquinas dedicadas', included: false },
      { text: 'Trilhas avançadas', included: false },
      { text: 'Mentoria', included: false },
      { text: 'Prioridade em labs', included: false }
    ]
  },
  {
    key: 'essential',
    name: 'Premium',
    description: 'Acesso completo a trilhas e labs sem limites',
    price: null,
    period: 'mensal',
    highlight: true,
    badge: 'Mais popular',
    features: [
      { text: 'Tudo do Gratuito', included: true },
      { text: 'Todas as trilhas e módulos', included: true },
      { text: 'Labs ilimitados', included: true },
      { text: 'Máquinas mais rápidas', included: true },
      { text: 'Suporte prioritário', included: true },
      { text: 'Rooms da comunidade', included: true },
      { text: 'Mentoria individual', included: false },
      { text: 'Certificações', included: false },
      { text: 'Prioridade máxima em labs', included: false }
    ]
  },
  {
    key: 'complete',
    name: 'Max',
    description: 'A experiência completa com mentoria e prioridade total',
    price: null,
    period: 'mensal',
    highlight: false,
    badge: null,
    features: [
      { text: 'Tudo do Premium', included: true },
      { text: 'Mentoria individual', included: true },
      { text: 'Certificações', included: true },
      { text: 'Prioridade máxima em labs', included: true },
      { text: 'Acesso antecipado a conteúdo', included: true },
      { text: 'Perfil verificado', included: true },
      { text: 'Descontos em eventos', included: true },
      { text: 'Canal exclusivo no Discord', included: true },
      { text: 'Review de writeups', included: true }
    ]
  }
]

function isCurrentPlan(planKey: string): boolean {
  return currentTier.value === planKey
}

function isUpgrade(planKey: string): boolean {
  const hierarchy = ['free', 'essential', 'complete']
  return hierarchy.indexOf(planKey) > hierarchy.indexOf(currentTier.value)
}
</script>

<template>
  <div class="min-h-screen bg-white/[0.02]">
    <div class="max-w-5xl mx-auto px-6 py-12">
      <NuxtLink
        to="/conta?tab=subscription"
        class="inline-flex items-center gap-1.5 text-xs text-white/30 hover:text-white/60 transition-colors mb-4"
      >
        <UIcon
          name="i-lucide-arrow-left"
          class="w-3.5 h-3.5"
        />
        Voltar para assinatura
      </NuxtLink>

      <!-- Header -->
      <div class="text-center mb-12">
        <h1 class="text-3xl font-bold tracking-tight text-white mb-3">
          Escolha seu plano
        </h1>
        <p class="text-sm text-white/40 max-w-lg mx-auto">
          Premium e Max oferecem acesso ilimitado a labs, todas as trilhas e máquinas mais rápidas para aprender sem limites
        </p>
      </div>

      <!-- Loading -->
      <div
        v-if="loading"
        class="flex items-center justify-center py-20"
      >
        <UIcon
          name="i-lucide-loader-2"
          class="w-6 h-6 animate-spin text-white/20"
        />
      </div>

      <!-- Plan cards -->
      <div
        v-else
        class="grid lg:grid-cols-3 gap-6"
      >
        <div
          v-for="plan in plans"
          :key="plan.key"
          class="relative rounded-xl border overflow-hidden flex flex-col"
          :class="plan.highlight
            ? 'border-emerald-500/30 bg-emerald-500/[0.03]'
            : 'border-white/[0.06] bg-white/[0.02]'"
        >
          <!-- Badge -->
          <div
            v-if="plan.badge"
            class="absolute top-0 right-0 text-[10px] font-bold tracking-wider uppercase px-3 py-1 rounded-bl-lg bg-emerald-500 text-black"
          >
            {{ plan.badge }}
          </div>

          <!-- Plan header -->
          <div class="p-6 border-b border-white/[0.06]">
            <div class="flex items-center gap-2 mb-2">
              <h3 class="text-lg font-bold text-white">
                {{ plan.name }}
              </h3>
              <span
                v-if="isCurrentPlan(plan.key)"
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded bg-white/[0.08] text-white/50"
              >
                Atual
              </span>
            </div>
            <p class="text-xs text-white/30 mb-4">
              {{ plan.description }}
            </p>
            <div class="flex items-baseline gap-1">
              <template v-if="plan.price">
                <span class="text-2xl font-bold text-white">{{ plan.price }}</span>
                <span class="text-xs text-white/30">/ {{ plan.period }}</span>
              </template>
              <template v-else>
                <span class="text-lg font-bold text-white/40">Em breve</span>
              </template>
            </div>
          </div>

          <!-- Features -->
          <div class="p-6 flex-1">
            <div class="flex flex-col gap-2.5">
              <div
                v-for="(feature, i) in plan.features"
                :key="i"
                class="flex items-start gap-2.5"
              >
                <UIcon
                  :name="feature.included ? 'i-lucide-check' : 'i-lucide-x'"
                  class="w-4 h-4 shrink-0 mt-0.5"
                  :class="feature.included ? 'text-emerald-400' : 'text-white/15'"
                />
                <span
                  class="text-sm"
                  :class="feature.included ? 'text-white/60' : 'text-white/20'"
                >
                  {{ feature.text }}
                </span>
              </div>
            </div>
          </div>

          <!-- CTA -->
          <div class="p-6 pt-0">
            <button
              v-if="isCurrentPlan(plan.key)"
              disabled
              class="w-full py-2.5 rounded-lg text-sm font-bold bg-white/[0.06] text-white/30 cursor-default"
            >
              Plano atual
            </button>
            <button
              v-else-if="isUpgrade(plan.key) && plan.price"
              class="w-full py-2.5 rounded-lg text-sm font-bold transition-all"
              :class="plan.highlight
                ? 'bg-emerald-500 text-black hover:bg-emerald-400'
                : 'bg-white text-black hover:bg-white/90'"
            >
              Assinar {{ plan.name }}
            </button>
            <button
              v-else-if="isUpgrade(plan.key)"
              disabled
              class="w-full py-2.5 rounded-lg text-sm font-bold bg-white/[0.04] text-white/25 border border-white/[0.08] cursor-not-allowed"
            >
              Em breve
            </button>
            <NuxtLink
              v-else
              to="/conta?tab=subscription"
              class="block w-full py-2.5 rounded-lg text-sm font-bold text-center bg-white/[0.04] text-white/40 border border-white/[0.08] hover:border-white/[0.12] transition-colors"
            >
              Gerenciar plano
            </NuxtLink>
          </div>
        </div>
      </div>

      <!-- FAQ / info -->
      <div class="mt-12 text-center">
        <p class="text-xs text-white/20">
          Todos os planos incluem acesso à plataforma, ranking, XP e certificados de trilha, cancelamento a qualquer momento.
        </p>
      </div>
    </div>
  </div>
</template>
