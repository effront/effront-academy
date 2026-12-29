<script setup lang="ts">
import { usePayloadCache } from '~/composables/usePayloadCache'

const payloadCache = usePayloadCache()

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
  banner?: string | null
}

const { data: templates, status } = useAsyncData('lab-templates', async () => {
  const res = await $api<{ templates: LabTemplate[] }>('/v1/labs/templates')
  return res.templates
},
{ server: false, getCachedData: payloadCache }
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
          class="w-6 h-6 text-ef-secondary"
        />
        <h1 class="text-2xl font-bold tracking-tight text-ef-primary">
          Laboratórios
        </h1>
      </div>
      <p class="text-sm text-ef-subdued mb-8">
        Máquinas vulneráveis para praticar, cada lab sobe um container isolado na sua rede VPN.
      </p>

      <!-- Filters -->
      <div class="flex items-center gap-2 mb-8">
        <button
          class="px-3 py-1.5 rounded-lg text-xs font-bold transition-all"
          :class="!selectedDifficulty
            ? 'bg-ef-container text-ef-primary border border-ef-emphasis'
            : 'text-ef-hint border border-transparent hover:text-ef-secondary'"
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
            : 'text-ef-hint border border-transparent hover:text-ef-secondary'"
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
          class="w-6 h-6 animate-spin text-ef-hint"
        />
      </div>

      <!-- Vazio: ou filtro sem resultado, ou catálogo ainda sem labs -->
      <div v-else-if="!filteredTemplates.length">
        <EfEmptyState
          v-if="selectedDifficulty"
          icon="i-lucide-filter-x"
          title="Nenhum lab nesse nível"
          description="Não há laboratórios nesse nível de dificuldade por enquanto, limpe o filtro para ver todos."
        >
          <template #action>
            <button
              class="px-3 py-1.5 rounded-lg text-xs font-bold bg-ef-container text-ef-primary border border-ef-emphasis hover:bg-ef-container-hover transition-colors"
              @click="selectedDifficulty = null"
            >
              Ver todos os labs
            </button>
          </template>
        </EfEmptyState>
        <EfEmptyState
          v-else
          icon="i-lucide-flask-conical"
          title="Catálogo em expansão"
          description="Novos laboratórios entram no catálogo com frequência, volte em breve para praticar com novas máquinas."
        />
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
            class="w-5 h-5 text-ef-hint shrink-0"
          />
          <div>
            <p class="text-xs text-ef-subdued">
              Os labs requerem conexão VPN via WireGuard, se ainda não configurou
              <NuxtLink
                to="/conectividade"
                class="text-ef-secondary underline underline-offset-2 hover:text-ef-primary transition-colors"
              >acesse a página de conectividade</NuxtLink>.
            </p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
