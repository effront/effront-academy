<script setup lang="ts">
// Card de challenge da listagem, mesma linguagem do LabCard: glyph da tecnologia
// dominante + halo por nível, em cima dos ef-tokens do design system.
interface Challenge {
  slug: string
  name: string
  category?: string | null
  difficulty: string
  is_free?: boolean
  xp_reward?: number | null
  total_solves?: number | null
  tags?: string[]
  technologies?: string[]
}

const props = defineProps<{
  challenge: Challenge
}>()

const { difficultyMeta } = useDifficulty()
const meta = computed(() => difficultyMeta(props.challenge.difficulty))

const { techIcon: resolveTechIcon } = useTechIcon()
const techIcon = computed(() => resolveTechIcon(props.challenge.technologies, props.challenge.category, 'i-lucide-flag'))

const stack = computed(() => {
  const techs = props.challenge.technologies ?? []
  const base = techs.length ? techs : (props.challenge.tags ?? [])
  return base.slice(0, 3)
})

const solves = computed(() => props.challenge.total_solves ?? 0)
const xp = computed(() => props.challenge.xp_reward ?? 0)

function formatSolves(n: number): string {
  if (n >= 1000) return `${(n / 1000).toFixed(1).replace('.0', '')}k`
  return String(n)
}
</script>

<template>
  <NuxtLink
    :to="`/challenges/${challenge.slug}`"
    class="ef-card ef-card-line group block overflow-hidden"
  >
    <!-- Capa: glyph da tecnologia + halo por nível -->
    <div class="relative h-24 flex items-center justify-center overflow-hidden border-b border-ef-secondary bg-ef-container-inset">
      <div
        class="absolute inset-0 opacity-60 transition-opacity duration-300 group-hover:opacity-100"
        :style="{ background: `radial-gradient(120% 130% at 50% 0%, ${meta.halo}, transparent 60%)` }"
      />
      <UIcon
        :name="techIcon"
        class="relative w-14 h-14 opacity-80 transition-all duration-300 group-hover:scale-105"
        :class="meta.text"
      />

      <span class="absolute top-2 left-2">
        <DifficultyBadge :difficulty="challenge.difficulty" />
      </span>

      <span
        v-if="challenge.is_free"
        class="absolute top-2 right-2 text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 backdrop-blur-sm"
      >Grátis</span>
    </div>

    <div class="p-4">
      <h3 class="text-sm font-bold text-ef-primary mb-2 truncate">
        {{ challenge.name }}
      </h3>

      <!-- Stack / técnicas -->
      <div
        v-if="stack.length"
        class="flex flex-wrap items-center gap-1.5 mb-3"
      >
        <EfChip
          v-for="chip in stack"
          :key="chip"
          mono
        >{{ chip }}</EfChip>
      </div>

      <!-- Rodapé: solves/novo + XP -->
      <div class="flex items-center justify-between pt-1">
        <div
          v-if="solves > 0"
          class="flex items-center gap-1 text-[10px] text-ef-hint"
        >
          <UIcon
            name="i-lucide-flag"
            class="w-3 h-3"
          />
          <span class="tabular-nums">{{ formatSolves(solves) }} resolveram</span>
        </div>
        <span
          v-else
          class="flex items-center gap-1 text-[10px] font-bold uppercase tracking-wider text-emerald-400/70"
        >
          <UIcon
            name="i-lucide-sparkles"
            class="w-3 h-3"
          />
          Novo
        </span>
        <span
          v-if="xp > 0"
          class="flex items-center gap-1 text-[10px] font-bold text-amber-300"
        >
          <UIcon
            name="i-lucide-zap"
            class="w-3 h-3"
          />
          +{{ xp }} XP
        </span>
      </div>
    </div>
  </NuxtLink>
</template>
