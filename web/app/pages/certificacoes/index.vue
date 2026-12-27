<script setup lang="ts">
import { usePayloadCache } from '~/composables/usePayloadCache'

const payloadCache = usePayloadCache()

useHead({ title: 'Certificações - Effront Academy' })

const { fetchAll } = useCertification()
const { isLoggedIn } = useAuth()

const serverError = ref(false)

const { data: certifications } = await useAsyncData('certifications', () =>
  fetchAll().catch((e: unknown) => {
    const err = e as { status?: number, statusCode?: number }
    const status = err.status || err.statusCode || 0
    if (status >= 500 || status === 0) {
      serverError.value = true
    }
    return []
  }),
{ getCachedData: payloadCache }
)

const statusColor = new Map<string, string>([
  ['published', 'text-green-400 bg-green-500/10 border-green-500/20'],
  ['draft', 'text-yellow-400 bg-yellow-500/10 border-yellow-500/20'],
  ['archived', 'text-neutral-400 bg-neutral-500/10 border-neutral-500/20']
])

function getStatusLabel(status: string) {
  if (status === 'published') return 'Disponível'
  if (status === 'draft') return 'Em breve'
  return 'Arquivada'
}

function formatPrice(price: number | null | undefined) {
  if (price === null || price === undefined) return 'A definir'
  return new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' }).format(price)
}
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Hero -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_60%_50%_at_50%_0%,rgba(255,255,255,0.03)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-6xl mx-auto px-6 pt-12 pb-10">
        <div class="flex items-start justify-between flex-wrap gap-6">
          <div>
            <div class="ef-kicker mb-3">
              Certificações profissionais
            </div>
            <h1
              class="text-4xl font-extrabold tracking-tight text-white mb-3"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Valide suas habilidades
            </h1>
            <p class="text-base text-white/50 max-w-lg leading-relaxed">
              Certificações práticas que comprovam sua capacidade técnica em cenários reais de segurança ofensiva, com exames hands-on e relatório profissional.
            </p>
          </div>
        </div>
      </div>
    </div>

    <div class="max-w-6xl mx-auto px-6 py-8">
      <!-- Server error banner -->
      <div
        v-if="serverError"
        class="mb-6 p-4 rounded-lg border border-red-500/20 bg-red-500/5 flex items-center gap-3"
      >
        <UIcon
          name="i-lucide-wifi-off"
          class="w-5 h-5 text-red-400 shrink-0"
        />
        <p class="text-sm text-red-300">
          Servidor indisponível, tente novamente em instantes
        </p>
      </div>

      <!-- Certification cards -->
      <div
        v-if="certifications?.length"
        class="grid grid-cols-1 md:grid-cols-2 gap-6"
      >
        <NuxtLink
          v-for="cert in certifications"
          :key="cert.hashid"
          :to="`/certificacoes/${cert.slug}`"
          class="group relative rounded-xl overflow-hidden transition-all duration-300 hover:-translate-y-1 hover:shadow-[0_8px_30px_rgba(0,0,0,0.3)]"
          style="background: linear-gradient(150deg, rgba(255,255,255,0.05), rgba(255,255,255,0.015)); border: 1px solid rgba(255,255,255,0.08);"
        >
          <!-- Top accent line -->
          <div class="absolute top-0 left-0 right-0 h-[2px] bg-gradient-to-r from-white/30 via-white/10 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300" />

          <div class="p-6">
            <!-- Header: abbreviation badge + status -->
            <div class="flex items-center justify-between mb-4">
              <span
                class="text-xs font-bold tracking-widest uppercase px-3 py-1 rounded-md bg-white/[0.06] text-white border border-white/[0.1]"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ cert.abbreviation }}
              </span>
              <span
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-full border"
                :class="statusColor.get(cert.status) ?? 'text-white/45 bg-white/5 border-white/10'"
              >
                {{ getStatusLabel(cert.status) }}
              </span>
            </div>

            <!-- Title -->
            <h2
              class="text-xl font-bold text-white mb-2 group-hover:text-white/90 transition-colors"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ cert.title }}
            </h2>

            <!-- Description -->
            <p class="text-sm text-white/40 leading-relaxed mb-5 line-clamp-2">
              {{ cert.description }}
            </p>

            <!-- Stats -->
            <div
              class="flex items-center gap-5 flex-wrap"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              <div class="flex items-center gap-1.5">
                <UIcon
                  name="i-lucide-clock"
                  class="w-3.5 h-3.5 text-white/25"
                />
                <span class="text-[11px] text-white/40 tabular-nums">{{ cert.exam_duration_days }} dias</span>
              </div>
              <div class="flex items-center gap-1.5">
                <UIcon
                  name="i-lucide-target"
                  class="w-3.5 h-3.5 text-white/25"
                />
                <span class="text-[11px] text-white/40 tabular-nums">{{ cert.passing_score }}% aprovação</span>
              </div>
              <div
                v-if="cert.voucher_price !== null"
                class="flex items-center gap-1.5"
              >
                <UIcon
                  name="i-lucide-credit-card"
                  class="w-3.5 h-3.5 text-white/25"
                />
                <span class="text-[11px] text-white/40">{{ formatPrice(cert.voucher_price) }}</span>
              </div>
            </div>

            <!-- Required path -->
            <div
              v-if="cert.required_path"
              class="mt-4 pt-4 border-t border-white/[0.06] flex items-center gap-2"
            >
              <UIcon
                name="i-lucide-route"
                class="w-3.5 h-3.5 text-white/20"
              />
              <span class="text-[11px] text-white/30">Requer trilha: <span class="text-white/50 font-medium">{{ cert.required_path.title }}</span></span>
            </div>

            <!-- CTA -->
            <div class="mt-5">
              <span class="inline-flex items-center gap-2 text-xs font-bold text-white/50 group-hover:text-white transition-colors">
                Ver detalhes
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3.5 h-3.5 group-hover:translate-x-1 transition-transform duration-300"
                />
              </span>
            </div>
          </div>
        </NuxtLink>
      </div>

      <!-- Empty state -->
      <div
        v-else-if="!serverError"
        class="border border-dashed border-white/[0.08] rounded-xl p-12 text-center"
      >
        <UIcon
          name="i-lucide-award"
          class="w-10 h-10 text-white/15 mx-auto mb-4"
        />
        <p class="text-sm text-white/42">
          Nenhuma certificação disponível no momento.
        </p>
        <p class="text-xs text-white/25 mt-2">
          Novas certificações serão adicionadas em breve.
        </p>
      </div>

      <!-- Info section -->
      <div class="mt-12 grid grid-cols-1 sm:grid-cols-3 gap-4">
        <div
          class="rounded-xl p-5"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
        >
          <UIcon
            name="i-lucide-terminal"
            class="w-5 h-5 text-white/25 mb-3"
          />
          <h3
            class="text-sm font-bold text-white mb-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Exame prático
          </h3>
          <p class="text-xs text-white/35 leading-relaxed">
            Sem múltipla escolha - você recebe um ambiente real para explorar e documentar vulnerabilidades.
          </p>
        </div>
        <div
          class="rounded-xl p-5"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
        >
          <UIcon
            name="i-lucide-file-text"
            class="w-5 h-5 text-white/25 mb-3"
          />
          <h3
            class="text-sm font-bold text-white mb-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Relatório profissional
          </h3>
          <p class="text-xs text-white/35 leading-relaxed">
            O resultado depende da qualidade do seu relatório técnico, como em um engajamento real.
          </p>
        </div>
        <div
          class="rounded-xl p-5"
          style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
        >
          <UIcon
            name="i-lucide-infinity"
            class="w-5 h-5 text-white/25 mb-3"
          />
          <h3
            class="text-sm font-bold text-white mb-1"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Sem expiração
          </h3>
          <p class="text-xs text-white/35 leading-relaxed">
            O certificado não expira, validando suas habilidades de forma permanente.
          </p>
        </div>
      </div>

      <!-- CTA for not logged in -->
      <div
        v-if="!isLoggedIn"
        class="mt-12 text-center"
      >
        <NuxtLink
          to="/register"
          class="inline-flex items-center gap-2 px-6 py-3 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_20px_rgba(255,255,255,0.15)]"
        >
          Criar conta para começar
        </NuxtLink>
      </div>
    </div>
  </div>
</template>
