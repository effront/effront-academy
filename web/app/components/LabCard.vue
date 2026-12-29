<script setup lang="ts">
// Card de lab da listagem, identidade visual vem da tecnologia dominante
// (glyph de marca) e do nivel (halo), em cima dos ef-tokens do design system.
interface Lab {
  id?: string
  slug?: string
  name: string
  description?: string | null
  difficulty: string
  category?: string | null
  tags?: string[]
  technologies?: string[]
  xp_reward?: number | null
  total_solves?: number | null
  banner?: string | null
}

const props = defineProps<{
  lab: Lab
  to: string
}>()

const { difficultyMeta } = useDifficulty()
const meta = computed(() => difficultyMeta(props.lab.difficulty))

const { techIcon: resolveTechIcon } = useTechIcon()
const techIcon = computed(() => resolveTechIcon(props.lab.technologies, props.lab.category, 'i-lucide-server'))

// Mostra as tecnologias (stack) como chips, caindo pras tags se nao houver stack.
const stack = computed(() => {
  const techs = props.lab.technologies ?? []
  const base = techs.length ? techs : (props.lab.tags ?? [])
  return base.slice(0, 3)
})

const solves = computed(() => props.lab.total_solves ?? 0)
const xp = computed(() => props.lab.xp_reward ?? 0)

function formatSolves(n: number): string {
  if (n >= 1000) return `${(n / 1000).toFixed(1).replace('.0', '')}k`
  return String(n)
}
</script>

<template>
  <NuxtLink
    :to="to"
    class="ef-card ef-card-line group block overflow-hidden"
  >
    <!-- Capa: banner real quando houver, senao glyph da tecnologia + halo por nivel -->
    <div class="relative h-28 overflow-hidden border-b border-ef-secondary bg-ef-container-inset">
      <template v-if="lab.banner">
        <img
          :src="lab.banner"
          :alt="lab.name"
          loading="lazy"
          class="absolute inset-0 w-full h-full object-cover transition-transform duration-300 group-hover:scale-105"
        >
        <!-- Gradiente pra legibilidade das estrelas/XP sobre a imagem -->
        <div class="absolute inset-0 bg-gradient-to-t from-black/55 via-transparent to-black/25" />
      </template>
      <div
        v-else
        class="absolute inset-0 flex items-center justify-center"
      >
        <div
          class="absolute inset-0 opacity-60 transition-opacity duration-300 group-hover:opacity-100"
          :style="{ background: `radial-gradient(120% 130% at 50% 0%, ${meta.halo}, transparent 60%)` }"
        />
        <UIcon
          :name="techIcon"
          class="relative w-16 h-16 opacity-80 transition-all duration-300 group-hover:scale-105"
          :class="meta.text"
        />
      </div>

      <!-- Dificuldade em estrelas (igual as trilhas) -->
      <span class="absolute top-2 left-2 inline-flex items-center bg-black/40 rounded-md px-1.5 py-0.5 backdrop-blur-sm">
        <DifficultyStars :difficulty="lab.difficulty" />
      </span>

      <!-- XP (sem caixa/borda, so o icone + texto com sombra pra legibilidade) -->
      <span
        v-if="xp > 0"
        class="absolute top-2 right-2 flex items-center gap-1 text-[10px] font-bold text-amber-300 drop-shadow-[0_1px_2px_rgba(0,0,0,0.85)]"
      >
        <XpIcon class="h-4" />
        +{{ xp }} XP
      </span>
    </div>

    <div class="p-4">
      <h3 class="text-sm font-bold text-ef-primary mb-1 truncate">
        {{ lab.name }}
      </h3>
      <p
        v-if="lab.description"
        class="text-xs text-ef-subdued leading-relaxed mb-3 line-clamp-2"
      >
        {{ lab.description }}
      </p>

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

      <!-- Rodapé: solves (quando houver) + ação -->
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
          class="inline-flex items-center"
        >
          <img
            src="/images/new.png"
            alt="Novo"
            class="h-6 w-auto invert opacity-80"
          >
        </span>
        <span class="inline-flex items-center gap-1 text-[11px] font-bold text-ef-secondary group-hover:text-ef-primary transition-colors">
          Abrir lab
          <UIcon
            name="i-lucide-arrow-right"
            class="w-3 h-3 transition-transform group-hover:translate-x-0.5"
          />
        </span>
      </div>
    </div>
  </NuxtLink>
</template>
