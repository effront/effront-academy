<script setup lang="ts">
// Progresso por trilha: lista cada trilha matriculada com barra de conclusao e um
// CTA pra retomar a proxima aula. Vazio = convite pra comecar uma trilha.
import type { ProgressPath } from '~/types/progress'

defineProps<{
  paths: ProgressPath[]
}>()
</script>

<template>
  <EfCard pad="md">
    <h3 class="text-sm font-semibold text-ef-primary mb-4">
      Progresso por trilha
    </h3>

    <EfEmptyState
      v-if="paths.length === 0"
      icon="i-lucide-route"
      title="Comece uma trilha para ver seu progresso"
      description="Escolha uma trilha e acompanhe sua evolução aula a aula por aqui."
    >
      <NuxtLink
        to="/trilhas"
        class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold text-emerald-400 border border-emerald-500/20 bg-emerald-500/10 hover:bg-emerald-500/20 transition-colors"
      >
        <UIcon
          name="i-lucide-compass"
          class="w-3.5 h-3.5"
        />
        Explorar trilhas
      </NuxtLink>
    </EfEmptyState>

    <ul
      v-else
      class="space-y-5"
    >
      <li
        v-for="p in paths"
        :key="p.slug"
      >
        <div class="flex items-baseline justify-between gap-3 mb-2">
          <NuxtLink
            :to="`/trilhas/${p.slug}`"
            class="text-sm font-medium text-ef-primary hover:text-emerald-400 transition-colors truncate"
          >
            {{ p.title }}
          </NuxtLink>
          <span class="text-xs text-ef-subdued tabular-nums shrink-0">
            {{ p.completed }}/{{ p.total }} aulas
          </span>
        </div>

        <EfProgressBar
          :value="p.percentage"
          tone="success"
          show-value
        />

        <NuxtLink
          v-if="p.next_lesson"
          :to="`/aulas/${p.next_lesson.hashid}`"
          class="group inline-flex items-center gap-1.5 mt-2.5 text-xs text-ef-secondary hover:text-emerald-400 transition-colors"
        >
          <UIcon
            name="i-lucide-play"
            class="w-3.5 h-3.5 text-emerald-400"
          />
          <span>Continuar de onde parou:</span>
          <span class="text-ef-primary group-hover:text-emerald-400 truncate">{{ p.next_lesson.title }}</span>
        </NuxtLink>
        <p
          v-else
          class="inline-flex items-center gap-1.5 mt-2.5 text-xs text-emerald-400"
        >
          <UIcon
            name="i-lucide-check-circle"
            class="w-3.5 h-3.5"
          />
          Trilha concluída
        </p>
      </li>
    </ul>
  </EfCard>
</template>
