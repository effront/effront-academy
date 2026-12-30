<script setup lang="ts">
import { computed } from 'vue'
import { useProgressSummary } from '~/composables/useProgressSummary'

definePageMeta({ middleware: 'auth' })

// Uma unica chamada ao agregador /v1/progress/summary alimenta todo o painel.
// Logica de periodo (persistido) + fetch vive no composable; a pagina so orquestra.
const { summary, pending, error, period, refresh } = useProgressSummary()

const showSkeleton = computed(() => pending.value && !summary.value)

// Aluno sem nenhum vinculo: sem trilhas, sem certificacoes e sem XP (rank nulo).
const isEmpty = computed(() =>
  !!summary.value
  && summary.value.paths.length === 0
  && summary.value.certifications.length === 0
  && summary.value.ranking.rank === null
)

// Atalho "continuar de onde parou" quando a recomendacao aponta uma aula.
const nextStep = computed(() => {
  const step = summary.value?.next_step
  if (!step || step.type !== 'lesson' || !step.lesson_hashid) return null
  return { hashid: step.lesson_hashid, title: step.lesson_title ?? step.title }
})
</script>

<template>
  <div class="py-16 px-6">
    <div class="max-w-5xl mx-auto">
      <div class="flex flex-wrap items-end justify-between gap-4 mb-8">
        <div>
          <h1 class="text-2xl font-bold tracking-tight text-ef-primary mb-2">
            Meu progresso
          </h1>
          <p class="text-sm text-ef-subdued">
            Acompanhe sua evolução nas trilhas, nos quizzes e nas certificações.
          </p>
        </div>
        <EfPeriodSelector
          v-if="summary && !isEmpty"
          v-model="period"
        />
      </div>

      <!-- Erro -->
      <EfCard
        v-if="error"
        pad="md"
      >
        <div class="flex flex-wrap items-center justify-between gap-4">
          <p class="text-sm text-ef-secondary">
            Não foi possível carregar seu progresso agora.
          </p>
          <UButton
            label="Tentar de novo"
            color="neutral"
            variant="outline"
            size="sm"
            @click="refresh()"
          />
        </div>
      </EfCard>

      <!-- Carregando -->
      <div
        v-else-if="showSkeleton"
        class="grid grid-cols-1 lg:grid-cols-2 gap-5"
        aria-hidden="true"
      >
        <div
          v-for="n in 4"
          :key="n"
          class="h-48 rounded-xl border border-ef-primary bg-ef-container animate-pulse"
        />
      </div>

      <!-- Vazio -->
      <EfEmptyState
        v-else-if="isEmpty"
        icon="i-lucide-compass"
        title="Comece uma trilha para ver seu progresso"
        description="Ao se matricular e concluir aulas, aqui aparecem sua sequência, XP, acerto em quizzes, progresso por trilha e sua posição no ranking."
      >
        <UButton
          to="/trilhas"
          label="Explorar trilhas"
          color="neutral"
          variant="outline"
          size="sm"
        />
      </EfEmptyState>

      <!-- Painel -->
      <div
        v-else-if="summary"
        class="flex flex-col gap-5"
      >
        <NuxtLink
          v-if="nextStep"
          :to="`/aulas/${nextStep.hashid}`"
          class="block"
        >
          <EfCard
            interactive
            pad="md"
          >
            <div class="flex items-center justify-between gap-4">
              <div class="flex items-center gap-3 min-w-0">
                <UIcon
                  name="i-lucide-play"
                  class="w-5 h-5 text-emerald-500 shrink-0"
                />
                <div class="min-w-0">
                  <p class="text-[11px] font-bold uppercase tracking-widest text-ef-subdued">
                    Continuar de onde parou
                  </p>
                  <p class="text-sm font-medium text-ef-primary truncate">
                    {{ nextStep.title }}
                  </p>
                </div>
              </div>
              <UIcon
                name="i-lucide-arrow-right"
                class="w-4 h-4 text-ef-subdued shrink-0"
              />
            </div>
          </EfCard>
        </NuxtLink>

        <NuxtLink
          to="/cerebro"
          class="block"
        >
          <EfCard
            interactive
            pad="md"
          >
            <div class="flex items-center justify-between gap-4">
              <div class="flex items-center gap-3 min-w-0">
                <UIcon
                  name="i-lucide-brain"
                  class="w-5 h-5 text-ef-subdued shrink-0"
                />
                <div class="min-w-0">
                  <p class="text-[11px] font-bold uppercase tracking-widest text-ef-subdued">
                    Segundo cérebro
                  </p>
                  <p class="text-sm font-medium text-ef-primary">
                    Abra o mapa do que você aprende e conecte suas notas e o diário
                  </p>
                </div>
              </div>
              <UIcon
                name="i-lucide-arrow-right"
                class="w-4 h-4 text-ef-subdued shrink-0"
              />
            </div>
          </EfCard>
        </NuxtLink>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-5 items-start">
          <div class="flex flex-col gap-5">
            <EfStreakCard
              :streak="summary.streak"
              :activity="summary.activity"
            />
            <EfPathProgressCard :paths="summary.paths" />
          </div>
          <div class="flex flex-col gap-5">
            <EfComparisonCard
              :xp="summary.xp"
              :lessons="summary.lessons"
              :quizzes="summary.quizzes"
            />
            <EfQuizAccuracyCard :quizzes="summary.quizzes" />
            <EfCertProgressCard :certifications="summary.certifications" />
            <EfRankCard :ranking="summary.ranking" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>
