<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { $api } = useApi()
const { difficultyMeta, difficulties } = useDifficulty()

interface LabTemplate {
  id: string
  name: string
  docker_image: string
  ram_limit: number
  exposed_ports: number[]
  description: string
  difficulty: string
  category: string
  tags?: string[]
  technologies?: string[]
  xp_reward?: number | null
  total_solves?: number | null
  image_url?: string | null
}

const { data: templates, status } = useAsyncData('lab-templates', async () => {
  const res = await $api<{ templates: LabTemplate[] }>('/v1/labs/templates')
  return res.templates
},
{ server: false }
)

const selectedDifficulty = ref<string | null>(null)

// Mostra apenas os níveis que aparecem no catálogo atual
const availableDifficulties = computed(() => {
  const present = new Set((templates.value || []).map(t => difficultyMeta(t.difficulty).key))
  return difficulties.filter(d => present.has(d.key))
})

const filteredTemplates = computed(() => {
  if (!templates.value) return []
  if (!selectedDifficulty.value) return templates.value
  return templates.value.filter(t => difficultyMeta(t.difficulty).key === selectedDifficulty.value)
})
</script>

<template>
  <div class="py-16 px-6 ef-page-glow">
    <div class="max-w-5xl mx-auto">
      <!-- Header -->
      <div class="flex items-center gap-3 mb-2">
        <UIcon
          name="i-lucide-flask-conical"
          class="w-6 h-6 text-white/50"
        />
        <h1 class="text-2xl font-bold tracking-tight text-white">
          Laboratórios
        </h1>
      </div>
      <p class="text-sm text-white/30 mb-8">
        Máquinas vulneráveis para praticar, cada lab sobe um container isolado na sua rede VPN.
      </p>

      <!-- Filters -->
      <div class="flex items-center gap-2 mb-8">
        <button
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="!selectedDifficulty
            ? 'bg-white/[0.08] text-white border border-white/[0.12]'
            : 'text-white/35 border border-transparent hover:text-white/60'"
          @click="selectedDifficulty = null"
        >
          Todos
        </button>
        <button
          v-for="cfg in availableDifficulties"
          :key="cfg.key"
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="selectedDifficulty === cfg.key
            ? `${cfg.bg} ${cfg.text} border ${cfg.border}`
            : 'text-white/35 border border-transparent hover:text-white/60'"
          @click="selectedDifficulty = selectedDifficulty === cfg.key ? null : cfg.key"
        >
          {{ cfg.label }}
        </button>
      </div>

      <!-- Loading -->
      <div
        v-if="status === 'pending'"
        class="flex items-center justify-center py-20"
      >
        <UIcon
          name="i-lucide-loader-2"
          class="w-6 h-6 animate-spin text-white/20"
        />
      </div>

      <!-- Empty / Coming soon -->
      <div
        v-else-if="!filteredTemplates.length"
        class="rounded-xl border border-dashed border-white/[0.08] p-12 text-center"
      >
        <div class="w-16 h-16 rounded-2xl bg-white/[0.03] border border-white/[0.06] flex items-center justify-center mx-auto mb-5">
          <UIcon
            name="i-lucide-flask-conical"
            class="w-8 h-8 text-white/15"
          />
        </div>
        <h3
          class="text-lg font-bold text-white mb-2"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Laboratórios em preparação
        </h3>
        <p class="text-sm text-white/35 max-w-md mx-auto leading-relaxed mb-6">
          Estamos configurando os ambientes de laboratório com máquinas vulneráveis como DVWA, WebGoat e Juice Shop, em breve você poderá praticar diretamente na plataforma.
        </p>
        <div
          class="flex items-center justify-center gap-6 text-[11px] text-white/25"
          style="font-family: 'JetBrains Mono', monospace;"
        >
          <div class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-container"
              class="w-3.5 h-3.5"
            />
            <span>Containers isolados</span>
          </div>
          <div class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-shield"
              class="w-3.5 h-3.5"
            />
            <span>Rede VPN dedicada</span>
          </div>
          <div class="flex items-center gap-1.5">
            <UIcon
              name="i-lucide-terminal"
              class="w-3.5 h-3.5"
            />
            <span>Acesso root</span>
          </div>
        </div>
      </div>

      <!-- Grid -->
      <div
        v-else
        class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4"
      >
        <LabCard
          v-for="template in filteredTemplates"
          :key="template.id"
          :lab="template"
          :to="`/labs/${template.id}`"
        />
      </div>

      <!-- VPN notice -->
      <div class="mt-10 p-5 ef-card">
        <div class="flex items-center gap-3">
          <UIcon
            name="i-lucide-shield"
            class="w-5 h-5 text-white/25 shrink-0"
          />
          <div>
            <p class="text-xs text-white/40">
              Os labs requerem conexão VPN via WireGuard, se ainda não configurou
              <NuxtLink
                to="/conectividade"
                class="text-white/60 underline underline-offset-2 hover:text-white transition-colors"
              >acesse a página de conectividade</NuxtLink>.
            </p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
