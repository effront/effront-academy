<script setup lang="ts">
// Proxima certificacao: progresso ate a elegibilidade de cada trilha com certificado.
// Elegivel vira pill de sucesso; senao mostra quantas aulas ainda faltam.
import type { ProgressCertification } from '~/types/progress'

defineProps<{
  certifications: ProgressCertification[]
}>()

function missingLabel(count: number): string {
  const aula = count === 1 ? 'aula' : 'aulas'
  return `faltam ${count} ${aula} para ficar elegível`
}
</script>

<template>
  <EfCard pad="md">
    <h3 class="flex items-center gap-2 text-sm font-semibold text-ef-primary mb-4">
      <UIcon
        name="i-lucide-graduation-cap"
        class="w-4 h-4 text-emerald-400"
      />
      Próxima certificação
    </h3>

    <EfEmptyState
      v-if="certifications.length === 0"
      icon="i-lucide-graduation-cap"
      title="Matricule-se numa trilha com certificação"
      description="Trilhas com certificado mostram aqui o quanto falta para você ficar elegível."
    />

    <ul
      v-else
      class="space-y-4"
    >
      <li
        v-for="cert in certifications"
        :key="cert.slug"
      >
        <div class="flex items-center justify-between gap-3 mb-2">
          <NuxtLink
            :to="`/certificacoes/${cert.slug}`"
            class="text-sm font-medium text-ef-secondary hover:text-ef-primary transition-colors truncate"
          >
            {{ cert.title }}
          </NuxtLink>
          <EfStatusPill
            v-if="cert.eligible"
            tone="success"
            label="Elegível"
            icon="i-lucide-check"
          />
        </div>
        <EfProgressBar
          :value="cert.percentage"
          tone="success"
          show-value
        />
        <p
          v-if="!cert.eligible"
          class="text-[11px] text-ef-subdued mt-1.5"
        >
          {{ missingLabel(cert.missing_count) }}
        </p>
      </li>
    </ul>
  </EfCard>
</template>
