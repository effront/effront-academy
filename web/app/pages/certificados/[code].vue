<script setup lang="ts">
definePageMeta({ auth: false })

const route = useRoute()
const code = route.params.code as string
const config = useRuntimeConfig()

const { isLoggedIn } = useAuth()
const loading = ref(true)
const notFound = ref(false)
const copied = ref(false)

interface CertDetail {
  hashid: string
  code: string
  issued_at: string
  pdf_url: string | null
  user_name: string
  path_title: string
  path_slug: string
  path_description: string
  estimated_hours: number
  is_owner: boolean
}

const cert = ref<CertDetail | null>(null)

onMounted(async () => {
  try {
    const res = await $fetch<CertDetail>(`${config.public.apiBase}/v1/certificates/${code}`)
    cert.value = res
  } catch {
    notFound.value = true
  } finally {
    loading.value = false
  }
})

function formatDate(iso: string) {
  const d = new Date(iso)
  const months = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
    'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'
  ]
  return `${d.getDate()} de ${months[d.getMonth()]} de ${d.getFullYear()}`
}

function shareLinkedIn() {
  const url = encodeURIComponent(window.location.href)
  const title = encodeURIComponent(`Certificado de conclusão - ${cert.value?.path_title}`)
  window.open(`https://www.linkedin.com/sharing/share-offsite/?url=${url}&title=${title}`, '_blank', 'width=600,height=400')
}

function shareTwitter() {
  const url = encodeURIComponent(window.location.href)
  const text = encodeURIComponent(`Concluí a trilha ${cert.value?.path_title} na Effront Academy!`)
  window.open(`https://twitter.com/intent/tweet?url=${url}&text=${text}`, '_blank', 'width=600,height=400')
}

function addToLinkedIn() {
  if (!cert.value) return
  const d = new Date(cert.value.issued_at)
  const params = new URLSearchParams({
    startTask: 'CERTIFICATION_NAME',
    name: `${cert.value.path_title} - Effront Academy`,
    organizationName: 'Effront Cybersecurity',
    issueYear: String(d.getFullYear()),
    issueMonth: String(d.getMonth() + 1),
    certUrl: window.location.href,
    certId: cert.value.code
  })
  window.open(`https://www.linkedin.com/profile/add?${params.toString()}`, '_blank', 'width=700,height=500')
}

function copyLink() {
  globalThis.navigator.clipboard.writeText(window.location.href)
  copied.value = true
  setTimeout(() => {
    copied.value = false
  }, 2000)
}

useHead({
  title: cert.value ? `Certificado - ${cert.value.user_name}` : 'Validar Certificado'
})
</script>

<template>
  <div class="min-h-screen px-4 sm:px-6 py-12 sm:py-16">
    <!-- Loading -->
    <div
      v-if="loading"
      class="flex items-center justify-center min-h-[60vh]"
    >
      <div class="text-center">
        <div class="w-8 h-8 border-2 border-white/20 border-t-white/60 rounded-full animate-spin mx-auto mb-4" />
        <p class="text-sm text-white/40">
          Validando certificado...
        </p>
      </div>
    </div>

    <!-- Not found -->
    <div
      v-else-if="notFound"
      class="flex items-center justify-center min-h-[60vh]"
    >
      <div class="max-w-md text-center">
        <div class="w-16 h-16 rounded-full bg-red-500/10 border border-red-500/20 flex items-center justify-center mx-auto mb-6">
          <UIcon
            name="i-lucide-x"
            class="w-8 h-8 text-red-400"
          />
        </div>
        <h1 class="text-xl font-bold text-white mb-2">
          Certificado não encontrado
        </h1>
        <p class="text-sm text-white/40 mb-6">
          A chave informada não corresponde a nenhum certificado emitido pela Effront Academy
        </p>
        <p class="text-xs text-white/25 font-mono mb-8">
          {{ code }}
        </p>
        <UButton
          to="/certificados"
          label="Meus certificados"
          color="neutral"
          variant="outline"
          size="sm"
        />
      </div>
    </div>

    <!-- Valid certificate - two column layout -->
    <div
      v-else-if="cert"
      class="max-w-6xl mx-auto"
    >
      <div class="grid grid-cols-1 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.3fr)] gap-8 lg:gap-12 items-start">
        <!-- Left column: info -->
        <div class="order-2 lg:order-1">
          <!-- Verified badge -->
          <div class="flex items-center gap-2 mb-6">
            <div class="w-5 h-5 rounded-full bg-green-500/20 flex items-center justify-center">
              <UIcon
                name="i-lucide-check"
                class="w-3 h-3 text-green-400"
              />
            </div>
            <span class="text-xs font-bold text-green-400 uppercase tracking-wider">Certificado verificado</span>
          </div>

          <!-- Title -->
          <h1 class="text-2xl sm:text-3xl font-extrabold text-white mb-2 tracking-tight">
            Certificado de Conclusão
          </h1>
          <p class="text-sm text-white/40 mb-8">
            Emitido pela Effront Academy
          </p>

          <!-- Student info -->
          <div class="space-y-5 mb-8">
            <div>
              <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                Aluno
              </p>
              <p class="text-lg font-bold text-white">
                {{ cert.user_name }}
              </p>
            </div>

            <div>
              <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                Trilha
              </p>
              <NuxtLink
                :to="isLoggedIn ? `/trilhas/${cert.path_slug}` : '/trilhas'"
                class="text-base font-semibold text-amber-400 hover:text-amber-300 transition-colors"
              >
                {{ cert.path_title }}
              </NuxtLink>
              <p
                v-if="cert.path_description"
                class="text-xs text-white/30 mt-1 line-clamp-2"
              >
                {{ cert.path_description }}
              </p>
            </div>

            <!-- Meta grid -->
            <div class="grid grid-cols-3 gap-4">
              <div>
                <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                  Data
                </p>
                <p class="text-sm text-white/70">
                  {{ formatDate(cert.issued_at) }}
                </p>
              </div>
              <div>
                <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                  Carga horaria
                </p>
                <p class="text-sm text-white/70">
                  {{ cert.estimated_hours }}h
                </p>
              </div>
              <div>
                <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                  Codigo
                </p>
                <p class="text-sm text-white/70 font-mono">
                  {{ cert.code }}
                </p>
              </div>
            </div>
          </div>

          <!-- Divider -->
          <div class="border-t border-white/[0.06] pt-6 mb-6" />

          <!-- Add to LinkedIn (owner only) -->
          <div
            v-if="cert.is_owner"
            class="mb-6"
          >
            <UButton
              color="neutral"
              variant="solid"
              size="sm"
              @click="addToLinkedIn"
            >
              <UIcon
                name="i-lucide-linkedin"
                class="w-4 h-4"
              />
              Adicionar ao LinkedIn
            </UButton>
          </div>

          <!-- Share section -->
          <div>
            <p class="text-[10px] text-white/25 uppercase tracking-widest mb-3">
              Compartilhar
            </p>
            <div class="flex items-center gap-2 flex-wrap">
              <UButton
                color="neutral"
                variant="outline"
                size="sm"
                @click="shareLinkedIn"
              >
                <UIcon
                  name="i-lucide-linkedin"
                  class="w-4 h-4"
                />
                LinkedIn
              </UButton>
              <UButton
                color="neutral"
                variant="outline"
                size="sm"
                @click="shareTwitter"
              >
                <UIcon
                  name="i-lucide-twitter"
                  class="w-4 h-4"
                />
                Twitter
              </UButton>
              <UButton
                color="neutral"
                variant="ghost"
                size="sm"
                @click="copyLink"
              >
                <UIcon
                  :name="copied ? 'i-lucide-check' : 'i-lucide-link'"
                  class="w-4 h-4"
                />
                {{ copied ? 'Copiado' : 'Copiar link' }}
              </UButton>
              <UButton
                :href="cert.pdf_url || undefined"
                :target="cert.pdf_url ? '_blank' : undefined"
                :disabled="!cert.pdf_url"
                color="neutral"
                variant="ghost"
                size="sm"
              >
                <UIcon
                  name="i-lucide-download"
                  class="w-4 h-4"
                />
                Baixar PDF
              </UButton>
            </div>
          </div>
        </div>

        <!-- Right column: certificate visual -->
        <div class="order-1 lg:order-2 lg:sticky lg:top-8">
          <div
            class="relative rounded-xl overflow-hidden border border-white/[0.08] shadow-2xl shadow-black/40"
            style="container-type: inline-size;"
          >
            <!-- Template background image -->
            <img
              src="/images/cert-template-dark.webp"
              alt=""
              class="w-full h-auto block"
            >

            <!-- Watermark overlay -->
            <div
              class="absolute inset-0 overflow-hidden pointer-events-none select-none"
              aria-hidden="true"
            >
              <div
                class="absolute inset-[-50%] flex flex-wrap items-center justify-center gap-x-[4%] gap-y-[6%] rotate-[-25deg] opacity-[0.025]"
              >
                <span
                  v-for="i in 40"
                  :key="i"
                  class="text-white uppercase tracking-[0.15em] whitespace-nowrap font-bold shrink-0"
                  style="font-size: clamp(0.6rem, 1.2vw, 0.85rem);"
                >
                  {{ cert.user_name }} - {{ cert.code }}
                </span>
              </div>
            </div>

            <!-- Content overlay with fixed percentage positions -->
            <div class="absolute inset-0 cert-overlay">
              <!-- "Certificamos que" -->
              <p
                class="absolute text-white/40 uppercase tracking-widest"
                style="top: 53%; left: 5%; font-size: 1.8cqi;"
              >
                Certificamos que
              </p>

              <!-- Student name -->
              <h2
                class="absolute text-white font-bold"
                style="top: 57%; left: 5%; font-size: 3.8cqi;"
              >
                {{ cert.user_name }}
              </h2>

              <!-- Path description -->
              <p
                class="absolute text-white/50 leading-snug"
                style="top: 65%; left: 5%; width: 60%; font-size: 1.8cqi;"
              >
                concluiu com sucesso a trilha
                <span class="text-amber-400 font-semibold whitespace-nowrap">{{ cert.path_title }}</span>,
                com um total de {{ cert.estimated_hours }} horas de conteudo, na plataforma Effront Academy
              </p>

              <!-- Code -->
              <div
                class="absolute"
                style="bottom: 16%; left: 5%;"
              >
                <p
                  class="text-white/25 uppercase tracking-wider"
                  style="font-size: 1.2cqi;"
                >
                  Codigo
                </p>
                <p
                  class="text-white/60 font-mono"
                  style="font-size: 2cqi;"
                >
                  {{ cert.code }}
                </p>
              </div>

              <!-- Date -->
              <div
                class="absolute text-center"
                style="bottom: 16%; left: 35%;"
              >
                <p
                  class="text-white/25 uppercase tracking-wider"
                  style="font-size: 1.2cqi;"
                >
                  Data
                </p>
                <p
                  class="text-white/60"
                  style="font-size: 2cqi;"
                >
                  {{ formatDate(cert.issued_at) }}
                </p>
              </div>

              <!-- Hours -->
              <div
                class="absolute text-center"
                style="bottom: 16%; left: 62%;"
              >
                <p
                  class="text-white/25 uppercase tracking-wider"
                  style="font-size: 1.2cqi;"
                >
                  Carga horaria
                </p>
                <p
                  class="text-white/60"
                  style="font-size: 2cqi;"
                >
                  {{ cert.estimated_hours }}h
                </p>
              </div>

              <!-- Signature -->
              <div
                class="absolute text-right"
                style="bottom: 7%; right: 5%;"
              >
                <img
                  src="/images/signature.webp"
                  alt="Assinatura"
                  class="opacity-60 invert mb-[2px] ml-auto"
                  style="height: 7cqi;"
                >
                <p
                  class="text-white/50 font-bold"
                  style="font-size: 1.8cqi;"
                >
                  Michael D. Bullet
                </p>
                <p
                  class="text-white/25"
                  style="font-size: 1.3cqi;"
                >
                  Fundador - Effront Cybersecurity
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Footer note -->
      <p class="text-center text-[10px] text-white/20 mt-10">
        Este certificado foi emitido pela plataforma Effront Academy e pode ser verificado a qualquer momento nesta pagina
      </p>
    </div>
  </div>
</template>
