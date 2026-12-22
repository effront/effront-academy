<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const route = useRoute()
const { $api } = useApi()
const { difficultyMeta } = useDifficulty()
const toast = useToast()

const slug = route.params.slug as string

interface ChallengeDetail {
  slug: string
  name: string
  category: string
  difficulty: string
  description: string | null
  is_free: boolean
  xp_reward: number | null
  total_solves: number | null
  image_url: string | null
  target_url: string | null
  tags: string[]
  technologies: string[]
}

interface StartResult {
  subdomain: string
  url: string
  expires_at: string
  stub: boolean
}

const { data: challenge, status } = useAsyncData(
  `challenge-${slug}`,
  () => $api<ChallengeDetail>(`/v1/challenges/${slug}`).catch(() => null),
  { server: false }
)

const meta = computed(() => difficultyMeta(challenge.value?.difficulty))

const environment = ref<StartResult | null>(null)
const starting = ref(false)
const stopping = ref(false)

const expiresDisplay = computed(() => {
  const expires = environment.value?.expires_at
  if (!expires) return ''
  return new Date(expires).toLocaleString('pt-BR')
})

function startChallenge() {
  if (starting.value) return
  starting.value = true
  $api<StartResult>(`/v1/challenges/${slug}/start`, { method: 'POST' })
    .then((res) => {
      environment.value = res
    })
    .catch((e: unknown) => {
      const err = e as { data?: { error?: { message?: string } } }
      toast.add({ title: err?.data?.error?.message || 'Erro ao iniciar challenge', color: 'error' })
    })
    .finally(() => {
      starting.value = false
    })
}

function stopChallenge() {
  if (stopping.value) return
  stopping.value = true
  $api(`/v1/challenges/${slug}/stop`, { method: 'POST' })
    .then(() => {
      environment.value = null
      toast.add({ title: 'Ambiente encerrado', color: 'neutral' })
    })
    .catch((e: unknown) => {
      const err = e as { data?: { error?: { message?: string } } }
      toast.add({ title: err?.data?.error?.message || 'Erro ao encerrar', color: 'error' })
    })
    .finally(() => {
      stopping.value = false
    })
}

useHead(() => ({ title: `${challenge.value?.name || 'Challenge'} - Effront Academy` }))
</script>

<template>
  <div class="py-16 px-6 ef-page-glow">
    <div class="max-w-3xl mx-auto">
      <!-- Loading -->
      <div
        v-if="status === 'pending'"
        class="flex items-center justify-center py-24"
      >
        <UIcon
          name="i-lucide-loader-2"
          class="w-6 h-6 animate-spin text-white/20"
        />
      </div>

      <!-- Nao encontrado -->
      <div
        v-else-if="!challenge"
        class="rounded-xl border border-dashed border-white/[0.08] p-12 text-center"
      >
        <div class="w-16 h-16 rounded-2xl bg-white/[0.03] border border-white/[0.06] flex items-center justify-center mx-auto mb-5">
          <UIcon
            name="i-lucide-flag-off"
            class="w-8 h-8 text-white/15"
          />
        </div>
        <h3 class="text-lg font-bold text-white mb-2">
          Challenge não encontrado
        </h3>
        <p class="text-sm text-white/35 max-w-md mx-auto leading-relaxed mb-6">
          Este challenge não existe ou ainda não foi publicado.
        </p>
        <NuxtLink
          to="/challenges"
          class="inline-flex items-center gap-2 px-4 py-2 rounded-md bg-white/[0.06] border border-white/[0.08] text-xs font-medium text-white/60 hover:text-white hover:border-white/[0.15] transition-colors"
        >
          <UIcon
            name="i-lucide-arrow-left"
            class="w-3.5 h-3.5"
          />
          Voltar para challenges
        </NuxtLink>
      </div>

      <!-- Conteudo -->
      <div v-else>
        <!-- Breadcrumb -->
        <div class="flex items-center gap-2 text-xs text-white/30 mb-8">
          <NuxtLink
            to="/challenges"
            class="hover:text-white/60 transition-colors"
          >
            Challenges
          </NuxtLink>
          <span>/</span>
          <span class="text-white/50">{{ challenge.name }}</span>
        </div>

        <!-- Header -->
        <div class="flex items-start gap-4 mb-8">
          <div class="w-14 h-14 rounded-xl bg-[#0d1117] border border-white/[0.06] flex items-center justify-center shrink-0 overflow-hidden">
            <img
              v-if="challenge.image_url"
              :src="challenge.image_url"
              :alt="challenge.name"
              class="w-full h-full object-cover"
            >
            <UIcon
              v-else
              name="i-lucide-flag"
              class="w-7 h-7"
              :class="meta.text"
            />
          </div>
          <div class="min-w-0">
            <h1 class="text-xl font-bold tracking-tight text-white">
              {{ challenge.name }}
            </h1>
            <div class="flex flex-wrap items-center gap-2 mt-2">
              <span
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border"
                :class="[meta.text, meta.bg, meta.border]"
              >{{ meta.label }}</span>
              <span
                v-if="challenge.category"
                class="text-[10px] font-medium px-1.5 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/45"
              >{{ challenge.category }}</span>
              <span
                v-if="challenge.is_free"
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md bg-emerald-500/10 text-emerald-400 border border-emerald-500/20"
              >Grátis</span>
              <span
                v-if="challenge.xp_reward"
                class="flex items-center gap-1 text-[10px] font-bold text-amber-300"
              >
                <UIcon
                  name="i-lucide-zap"
                  class="w-3 h-3"
                />
                +{{ challenge.xp_reward }} XP
              </span>
            </div>
          </div>
        </div>

        <!-- Descricao -->
        <div
          v-if="challenge.description"
          class="rounded-lg border border-white/[0.06] bg-[#0d1117] p-5 mb-5"
        >
          <p class="text-sm text-white/45 leading-relaxed whitespace-pre-line">
            {{ challenge.description }}
          </p>
          <div
            v-if="challenge.total_solves"
            class="flex items-center gap-1.5 mt-4 text-xs text-white/25"
          >
            <UIcon
              name="i-lucide-flag"
              class="w-3.5 h-3.5"
            />
            <span class="tabular-nums">{{ challenge.total_solves }} resolveram</span>
          </div>
        </div>

        <!-- Tags e tecnologias -->
        <div
          v-if="challenge.technologies?.length || challenge.tags?.length"
          class="flex flex-wrap items-center gap-1.5 mb-5"
        >
          <span
            v-for="tech in challenge.technologies"
            :key="`tech-${tech}`"
            class="text-[10px] font-medium px-1.5 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/45"
          >{{ tech }}</span>
          <span
            v-for="tag in challenge.tags"
            :key="`tag-${tag}`"
            class="text-[10px] font-medium px-1.5 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/45"
          >{{ tag }}</span>
        </div>

        <!-- Ambiente -->
        <div class="rounded-lg border border-white/[0.06] bg-[#0d1117] overflow-hidden">
          <div class="px-5 py-3.5 border-b border-white/[0.06] flex items-center gap-3">
            <UIcon
              name="i-lucide-globe"
              class="w-4 h-4 text-white/25"
            />
            <span class="text-sm font-medium text-white/60">Ambiente</span>
            <span
              v-if="environment"
              class="flex items-center gap-1.5 px-2 py-0.5 rounded-full bg-emerald-500/10 border border-emerald-500/20"
            >
              <span class="w-1.5 h-1.5 rounded-full bg-emerald-400 animate-pulse" />
              <span class="text-[10px] font-semibold text-emerald-400 uppercase tracking-wider">Ativo</span>
            </span>
          </div>

          <!-- Inativo -->
          <div
            v-if="!environment"
            class="p-6 text-center"
          >
            <p class="text-sm text-white/35 mb-5">
              Inicie o challenge para receber a URL de um ambiente isolado, capture a flag e ganhe XP.
            </p>
            <button
              class="inline-flex items-center gap-2 px-6 py-2.5 rounded-md bg-emerald-500/90 text-sm font-semibold text-black hover:bg-emerald-400 transition-colors disabled:opacity-50"
              :disabled="starting"
              @click="startChallenge"
            >
              <UIcon
                :name="starting ? 'i-lucide-loader-2' : 'i-lucide-play'"
                class="w-4 h-4"
                :class="{ 'animate-spin': starting }"
              />
              Iniciar challenge
            </button>
          </div>

          <!-- Ativo -->
          <div
            v-else
            class="p-5"
          >
            <div class="rounded-md bg-white/[0.02] border border-white/[0.05] p-4 mb-4">
              <p class="text-[10px] font-medium text-white/20 uppercase tracking-wider mb-2">
                URL do ambiente
              </p>
              <a
                :href="environment.url"
                target="_blank"
                rel="noopener noreferrer"
                class="text-sm font-mono font-semibold text-emerald-400 hover:text-emerald-300 transition-colors break-all"
              >{{ environment.url }}</a>
              <p
                v-if="expiresDisplay"
                class="text-[11px] text-white/25 mt-2"
              >
                Expira em {{ expiresDisplay }}
              </p>
            </div>

            <div class="flex items-start gap-2.5 rounded-md bg-amber-500/[0.06] border border-amber-500/15 p-3.5 mb-4">
              <UIcon
                name="i-lucide-triangle-alert"
                class="w-4 h-4 text-amber-400/80 shrink-0 mt-0.5"
              />
              <p class="text-xs text-amber-200/70 leading-relaxed">
                O provisionamento real do ambiente ainda está em preparação, esta é uma URL simulada para validar o fluxo, o alvo acessível será liberado em breve.
              </p>
            </div>

            <button
              class="flex items-center gap-2 px-4 py-2 rounded-md bg-red-500/8 border border-red-500/15 text-xs font-medium text-red-400/70 hover:text-red-400 hover:border-red-500/30 transition-colors disabled:opacity-50"
              :disabled="stopping"
              @click="stopChallenge"
            >
              <UIcon
                :name="stopping ? 'i-lucide-loader-2' : 'i-lucide-square'"
                class="w-3.5 h-3.5"
                :class="{ 'animate-spin': stopping }"
              />
              Encerrar
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
