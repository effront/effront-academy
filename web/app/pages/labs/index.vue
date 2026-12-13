<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { $api } = useApi()

interface LabTemplate {
  id: string
  name: string
  docker_image: string
  ram_limit: number
  exposed_ports: number[]
  description: string
  difficulty: 'beginner' | 'intermediate' | 'advanced'
  category: string
}

const { data: templates, status } = useAsyncData('lab-templates', async () => {
  const res = await $api<{ templates: LabTemplate[] }>('/v1/labs/templates')
  return res.templates
},
{ server: false }
)

const difficultyConfig: Record<string, { label: string, color: string, bg: string, border: string }> = {
  beginner: { label: 'Iniciante', color: 'text-emerald-400', bg: 'bg-emerald-500/10', border: 'border-emerald-500/20' },
  intermediate: { label: 'Intermediário', color: 'text-orange-400', bg: 'bg-orange-500/10', border: 'border-orange-500/20' },
  advanced: { label: 'Avançado', color: 'text-red-400', bg: 'bg-red-500/10', border: 'border-red-500/20' }
}

const selectedDifficulty = ref<string | null>(null)

const filteredTemplates = computed(() => {
  if (!templates.value) return []
  if (!selectedDifficulty.value) return templates.value
  return templates.value.filter(t => t.difficulty === selectedDifficulty.value)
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
          v-for="(cfg, key) in difficultyConfig"
          :key="key"
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="selectedDifficulty === key
            ? `${cfg.bg} ${cfg.color} border ${cfg.border}`
            : 'text-white/35 border border-transparent hover:text-white/60'"
          @click="selectedDifficulty = selectedDifficulty === key ? null : key"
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
        <NuxtLink
          v-for="template in filteredTemplates"
          :key="template.id"
          :to="`/labs/${template.id}`"
          class="ef-card ef-card-line group block"
        >
          <div class="p-5">
            <!-- Header -->
            <div class="flex items-start justify-between mb-3">
              <div class="w-10 h-10 rounded-xl bg-white/[0.04] border border-white/[0.06] flex items-center justify-center">
                <UIcon
                  name="i-lucide-server"
                  class="w-5 h-5 text-white/30"
                />
              </div>
              <span
                v-if="difficultyConfig[template.difficulty]"
                class="text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border"
                :class="[difficultyConfig[template.difficulty]!.color, difficultyConfig[template.difficulty]!.bg, difficultyConfig[template.difficulty]!.border]"
              >{{ difficultyConfig[template.difficulty]!.label }}</span>
            </div>

            <!-- Info -->
            <h3 class="text-sm font-bold text-white mb-1 group-hover:text-white/90 transition-colors">
              {{ template.name }}
            </h3>
            <p class="text-xs text-white/35 leading-relaxed mb-4 line-clamp-2">
              {{ template.description }}
            </p>

            <!-- Meta -->
            <div class="flex items-center gap-3 text-[10px] text-white/25">
              <div class="flex items-center gap-1">
                <UIcon
                  name="i-lucide-hard-drive"
                  class="w-3 h-3"
                />
                <span>{{ template.ram_limit }} MB</span>
              </div>
              <div class="flex items-center gap-1">
                <UIcon
                  name="i-lucide-network"
                  class="w-3 h-3"
                />
                <span>{{ template.exposed_ports.join(', ') }}</span>
              </div>
              <div
                v-if="template.category"
                class="flex items-center gap-1"
              >
                <UIcon
                  name="i-lucide-tag"
                  class="w-3 h-3"
                />
                <span>{{ template.category }}</span>
              </div>
            </div>
          </div>
        </NuxtLink>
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
