<script setup lang="ts">
import { computed } from 'vue'

definePageMeta({ auth: false })

const route = useRoute()
const code = computed(() => route.params.code as string)
const config = useRuntimeConfig()
const { isLoggedIn } = useAuth()

const loading = ref(true)
const notFound = ref(false)
const copied = ref(false)

// Path certificate (trilha completion)
interface PathCertDetail {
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

// Exam certification (ECWP)
interface ExamCertDetail {
  valid: boolean
  holder_name: string
  certification_title: string
  abbreviation: string
  badge_image_url: string | null
  pdf_url: string | null
  description: string | null
  qr_data_uri: string | null
  issued_at: string
  code: string
  score: number | null
}

const certType = ref<'exam' | 'path' | null>(null)
const pathCert = ref<PathCertDetail | null>(null)
const examCert = ref<ExamCertDetail | null>(null)

// Habilidades validadas por certificacao (curadas por sigla).
const SKILLS_BY_ABBR = new Map<string, string[]>([
  ['ECWP', [
    'Reconhecimento e mapeamento web',
    'Burp Suite',
    'SQL injection',
    'Cross-site scripting (XSS)',
    'Falhas de autenticação e sessão',
    'Controle de acesso e IDOR',
    'Upload de arquivos e LFI/RFI',
    'Server-side request forgery (SSRF)',
    'Exploração de APIs REST',
    'Relatório profissional de pentest'
  ]]
])

const examSkills = computed(() => {
  const abbr = examCert.value?.abbreviation
  return abbr ? (SKILLS_BY_ABBR.get(abbr) ?? []) : []
})

async function tryExamVerification(certCode: string): Promise<boolean> {
  try {
    const res = await $fetch<ExamCertDetail>(
      `${config.public.apiBase}/v1/certifications/verify`,
      { params: { code: certCode } }
    )
    if (res.valid) {
      examCert.value = res
      certType.value = 'exam'
      return true
    }
    return false
  } catch {
    return false
  }
}

async function tryPathCertificate(certCode: string): Promise<boolean> {
  try {
    const res = await $fetch<PathCertDetail>(
      `${config.public.apiBase}/v1/certificates/${certCode}`
    )
    pathCert.value = res
    certType.value = 'path'
    return true
  } catch {
    return false
  }
}

onMounted(async () => {
  const certCode = code.value
  // Try exam certification first, then path certificate
  const foundExam = await tryExamVerification(certCode)
  if (!foundExam) {
    const foundPath = await tryPathCertificate(certCode)
    if (!foundPath) {
      notFound.value = true
    }
  }
  loading.value = false
})

function formatDate(iso: string) {
  const d = new Date(iso)
  const months = [
    'janeiro', 'fevereiro', 'marco', 'abril', 'maio', 'junho',
    'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'
  ]
  return `${d.getDate()} de ${months[d.getMonth()]} de ${d.getFullYear()}`
}

// Data curta (igual ao PDF do certificado) pro overlay do hero.
function formatDateShort(iso: string) {
  const d = new Date(iso)
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
  return `${months[d.getMonth()]} ${d.getDate()}, ${d.getFullYear()}`
}

function shareLinkedIn() {
  const url = encodeURIComponent(window.location.href)
  const title = certType.value === 'exam'
    ? encodeURIComponent(`Certificacao ${examCert.value?.abbreviation} - Effront Academy`)
    : encodeURIComponent(`Certificado de conclusao - ${pathCert.value?.path_title}`)
  window.open(
    `https://www.linkedin.com/sharing/share-offsite/?url=${url}&title=${title}`,
    '_blank',
    'width=600,height=400'
  )
}

function shareTwitter() {
  const url = encodeURIComponent(window.location.href)
  const text = certType.value === 'exam'
    ? encodeURIComponent(`Obtive a certificacao ${examCert.value?.abbreviation} - ${examCert.value?.certification_title} pela Effront Academy!`)
    : encodeURIComponent(`Concluí a trilha ${pathCert.value?.path_title} na Effront Academy!`)
  window.open(
    `https://twitter.com/intent/tweet?url=${url}&text=${text}`,
    '_blank',
    'width=600,height=400'
  )
}

function addToLinkedIn() {
  const cert = certType.value === 'exam' ? examCert.value : pathCert.value
  if (!cert) return
  const d = new Date(cert.issued_at)
  const certName = certType.value === 'exam'
    ? `${examCert.value?.certification_title} (${examCert.value?.abbreviation}) - Effront Academy`
    : `${pathCert.value?.path_title} - Effront Academy`
  const params = new URLSearchParams({
    startTask: 'CERTIFICATION_NAME',
    name: certName,
    organizationName: 'Effront Cybersecurity',
    issueYear: String(d.getFullYear()),
    issueMonth: String(d.getMonth() + 1),
    certUrl: window.location.href,
    certId: cert.code
  })
  window.open(
    `https://www.linkedin.com/profile/add?${params.toString()}`,
    '_blank',
    'width=700,height=500'
  )
}

function copyLink() {
  globalThis.navigator.clipboard.writeText(window.location.href)
  copied.value = true
  setTimeout(() => {
    copied.value = false
  }, 2000)
}

const pageTitle = computed(() => {
  if (certType.value === 'exam' && examCert.value) {
    return `${examCert.value.abbreviation} - ${examCert.value.holder_name}`
  }
  if (certType.value === 'path' && pathCert.value) {
    return `Certificado - ${pathCert.value.user_name}`
  }
  return 'Validar Certificado'
})

useHead({ title: pageTitle })

useSeoMeta({
  ogTitle: pageTitle,
  ogDescription: computed(() => {
    if (certType.value === 'exam' && examCert.value) {
      return `Certificacao ${examCert.value.abbreviation} verificada - ${examCert.value.certification_title}`
    }
    if (certType.value === 'path' && pathCert.value) {
      return `Certificado de conclusao da trilha ${pathCert.value.path_title} - Effront Academy`
    }
    return 'Verificacao de certificado - Effront Academy'
  })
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
          Certificado nao encontrado
        </h1>
        <p class="text-sm text-white/40 mb-6">
          A chave informada nao corresponde a nenhum certificado emitido pela Effront Academy
        </p>
        <p class="text-xs text-white/25 font-mono mb-8">
          {{ code }}
        </p>
        <UButton
          to="/certificados"
          label="Verificar outro"
          color="neutral"
          variant="outline"
          size="sm"
        />
      </div>
    </div>

    <!-- ===== EXAM CERTIFICATION (ECWP) ===== -->
    <div
      v-else-if="certType === 'exam' && examCert"
      class="max-w-6xl mx-auto"
    >
      <!-- Hero: certificado em destaque -->
      <div class="mb-12">
        <div
          class="relative mx-auto w-full max-w-3xl rounded-xl overflow-hidden border border-white/[0.08] shadow-2xl shadow-black/50"
          style="container-type: inline-size;"
        >
          <img
            src="/images/cert-ecwp-template.webp"
            alt="Certificado ECWP"
            class="w-full h-auto block"
          >
          <!-- Overlay com os dados dinamicos -->
          <div class="absolute inset-0 select-none pointer-events-none">
            <!-- Nome -->
            <p
              class="absolute font-bold leading-none"
              style="top: 19.5%; left: 30%; width: 62%; text-align: center; font-size: 3.9cqi; color: #0A0F1E; font-family: var(--font-display);"
            >
              {{ examCert.holder_name }}
            </p>
            <!-- Assinatura -->
            <img
              src="/images/signature.webp"
              alt=""
              aria-hidden="true"
              class="absolute"
              style="top: 73.5%; left: 29%; width: 20%;"
            >
            <!-- Data -->
            <p
              class="absolute font-bold"
              style="top: 81.4%; left: 53.5%; width: 14%; text-align: center; font-size: 1.5cqi; color: #4B5563;"
            >
              {{ formatDateShort(examCert.issued_at) }}
            </p>
            <!-- Credential ID -->
            <p
              class="absolute font-mono"
              style="top: 90.8%; left: 41.7%; width: 23.5%; text-align: center; font-size: 1.4cqi; color: #4B5563;"
            >
              {{ examCert.code }}
            </p>
            <!-- QR -->
            <img
              v-if="examCert.qr_data_uri"
              :src="examCert.qr_data_uri ?? undefined"
              alt=""
              aria-hidden="true"
              class="absolute"
              style="top: 80.3%; left: 71.1%; width: 6.8%;"
            >
            <!-- Badge oficial -->
            <img
              v-if="examCert.badge_image_url"
              :src="examCert.badge_image_url ?? undefined"
              :alt="examCert.abbreviation"
              class="absolute"
              style="top: 71.5%; left: 82.2%; width: 15%;"
            >
          </div>
        </div>
      </div>

      <!-- Conteudo: detalhes + sidebar -->
      <div class="grid grid-cols-1 lg:grid-cols-[minmax(0,1fr)_minmax(0,320px)] gap-8 lg:gap-12 items-start">
        <!-- Coluna principal -->
        <div class="order-2 lg:order-1">
          <!-- Verificada -->
          <div class="flex items-center gap-2 mb-5">
            <div class="w-5 h-5 rounded-full bg-green-500/20 flex items-center justify-center">
              <UIcon
                name="i-lucide-check"
                class="w-3 h-3 text-green-400"
              />
            </div>
            <span class="text-xs font-bold text-green-400 uppercase tracking-wider">Certificação verificada</span>
          </div>

          <h1 class="text-3xl sm:text-4xl font-extrabold text-white tracking-tight mb-1">
            {{ examCert.certification_title }}
          </h1>
          <p class="text-lg font-bold text-amber-400 mb-8">
            ({{ examCert.abbreviation }})
          </p>

          <!-- Meta -->
          <div class="grid grid-cols-2 sm:grid-cols-3 gap-5 mb-8">
            <div>
              <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                Emitido para
              </p>
              <p class="text-sm font-bold text-white">
                {{ examCert.holder_name }}
              </p>
            </div>
            <div>
              <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                Emitido em
              </p>
              <p class="text-sm text-white/70">
                {{ formatDate(examCert.issued_at) }}
              </p>
            </div>
            <div v-if="examCert.score !== null && examCert.score !== undefined">
              <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                Nota
              </p>
              <p class="text-sm text-white/70 tabular-nums">
                {{ examCert.score }}/100
              </p>
            </div>
          </div>

          <!-- Descricao -->
          <div
            v-if="examCert.description"
            class="mb-8"
          >
            <p class="text-[10px] text-white/25 uppercase tracking-widest mb-2">
              Sobre a certificação
            </p>
            <p class="text-sm text-white/60 leading-relaxed whitespace-pre-line">
              {{ examCert.description }}
            </p>
          </div>

          <!-- Habilidades -->
          <div v-if="examSkills.length">
            <p class="text-[10px] text-white/25 uppercase tracking-widest mb-3">
              Habilidades validadas
            </p>
            <div class="flex flex-wrap gap-2">
              <span
                v-for="skill in examSkills"
                :key="skill"
                class="text-xs font-medium text-amber-300/90 px-3 py-1.5 rounded-full border border-amber-500/20 bg-amber-500/[0.06]"
              >
                {{ skill }}
              </span>
            </div>
          </div>
        </div>

        <!-- Sidebar -->
        <div class="order-1 lg:order-2 space-y-4 lg:sticky lg:top-8">
          <!-- Baixar / compartilhar -->
          <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] p-5">
            <p class="text-sm font-bold text-white mb-1">
              Esta credencial
            </p>
            <p class="text-xs text-white/40 mb-4">
              Baixe o certificado ou compartilhe
            </p>
            <UButton
              v-if="examCert.pdf_url"
              color="warning"
              variant="solid"
              size="md"
              block
              class="mb-2"
              :href="examCert.pdf_url"
              target="_blank"
            >
              <UIcon
                name="i-lucide-download"
                class="w-4 h-4"
              />
              Baixar certificado
            </UButton>
            <UButton
              color="neutral"
              variant="outline"
              size="md"
              block
              class="mb-2"
              @click="addToLinkedIn"
            >
              <UIcon
                name="i-lucide-linkedin"
                class="w-4 h-4"
              />
              Adicionar ao LinkedIn
            </UButton>
            <div class="flex items-center gap-2">
              <UButton
                color="neutral"
                variant="outline"
                size="sm"
                class="flex-1 justify-center"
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
                class="flex-1 justify-center"
                @click="copyLink"
              >
                <UIcon
                  :name="copied ? 'i-lucide-check' : 'i-lucide-link'"
                  class="w-4 h-4"
                />
                {{ copied ? 'Copiado' : 'Copiar link' }}
              </UButton>
            </div>
          </div>

          <!-- Verificacao -->
          <div class="rounded-xl border border-white/[0.06] bg-white/[0.02] p-5">
            <div class="flex items-center gap-2 mb-3">
              <UIcon
                name="i-lucide-shield-check"
                class="w-4 h-4 text-green-400"
              />
              <p class="text-sm font-bold text-white">
                Verificação
              </p>
            </div>
            <p class="text-xs text-white/40 mb-1">
              Emitida por um emissor verificado
            </p>
            <p class="text-xs text-white/50 font-semibold mb-4">
              Effront Academy
            </p>
            <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
              Código de verificação
            </p>
            <p class="text-xs text-white/70 font-mono break-all">
              {{ examCert.code }}
            </p>
          </div>
        </div>
      </div>

      <!-- Nota de autenticidade -->
      <p class="text-center text-[10px] text-white/20 mt-10">
        Esta certificação foi emitida pela Effront Academy e é autêntica, a verificação é pública e pode ser consultada a qualquer momento nesta página
      </p>
    </div>

    <!-- ===== PATH CERTIFICATE (trilha) ===== -->
    <div
      v-else-if="certType === 'path' && pathCert"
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
            Certificado de Conclusao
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
                {{ pathCert.user_name }}
              </p>
            </div>

            <div>
              <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                Trilha
              </p>
              <NuxtLink
                :to="isLoggedIn ? `/trilhas/${pathCert.path_slug}` : '/trilhas'"
                class="text-base font-semibold text-amber-400 hover:text-amber-300 transition-colors"
              >
                {{ pathCert.path_title }}
              </NuxtLink>
              <p
                v-if="pathCert.path_description"
                class="text-xs text-white/30 mt-1 line-clamp-2"
              >
                {{ pathCert.path_description }}
              </p>
            </div>

            <!-- Meta grid -->
            <div class="grid grid-cols-3 gap-4">
              <div>
                <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                  Data
                </p>
                <p class="text-sm text-white/70">
                  {{ formatDate(pathCert.issued_at) }}
                </p>
              </div>
              <div>
                <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                  Carga horaria
                </p>
                <p class="text-sm text-white/70">
                  {{ pathCert.estimated_hours }}h
                </p>
              </div>
              <div>
                <p class="text-[10px] text-white/25 uppercase tracking-widest mb-1">
                  Codigo
                </p>
                <p class="text-sm text-white/70 font-mono">
                  {{ pathCert.code }}
                </p>
              </div>
            </div>
          </div>

          <!-- Divider -->
          <div class="border-t border-white/[0.06] pt-6 mb-6" />

          <!-- Add to LinkedIn (owner only) -->
          <div
            v-if="pathCert.is_owner"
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
                :href="pathCert.pdf_url || undefined"
                :target="pathCert.pdf_url ? '_blank' : undefined"
                :disabled="!pathCert.pdf_url"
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
                  {{ pathCert.user_name }} - {{ pathCert.code }}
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
                {{ pathCert.user_name }}
              </h2>

              <!-- Path description -->
              <p
                class="absolute text-white/50 leading-snug"
                style="top: 65%; left: 5%; width: 60%; font-size: 1.8cqi;"
              >
                concluiu com sucesso a trilha
                <span class="text-amber-400 font-semibold whitespace-nowrap">{{ pathCert.path_title }}</span>,
                com um total de {{ pathCert.estimated_hours }} horas de conteudo, na plataforma Effront Academy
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
                  {{ pathCert.code }}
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
                  {{ formatDate(pathCert.issued_at) }}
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
                  {{ pathCert.estimated_hours }}h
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
