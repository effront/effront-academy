<script setup lang="ts">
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
  image_url?: string | null
}

const props = defineProps<{
  lab: Lab
  to: string
}>()

const { difficultyMeta } = useDifficulty()

const meta = computed(() => difficultyMeta(props.lab.difficulty))

const chips = computed(() => {
  const list: string[] = []
  if (props.lab.category) list.push(props.lab.category)
  for (const t of props.lab.technologies ?? []) list.push(t)
  for (const t of props.lab.tags ?? []) list.push(t)
  return list.slice(0, 3)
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
    <!-- Thumbnail com halo por dificuldade -->
    <div class="relative h-28 flex items-center justify-center overflow-hidden border-b border-white/[0.05]">
      <div
        class="absolute inset-0 opacity-70 transition-opacity duration-300 group-hover:opacity-100"
        :style="{ background: `radial-gradient(110% 120% at 50% 0%, ${meta.halo}, transparent 62%)` }"
      />
      <img
        v-if="lab.image_url"
        :src="lab.image_url"
        :alt="lab.name"
        class="relative w-full h-full object-cover opacity-80 group-hover:opacity-100 transition-opacity"
      >
      <div
        v-else
        class="relative w-12 h-12 rounded-xl bg-black/30 border flex items-center justify-center"
        :class="meta.border"
      >
        <UIcon
          name="i-lucide-server"
          class="w-6 h-6"
          :class="meta.text"
        />
      </div>

      <!-- Badge de dificuldade -->
      <span
        class="absolute top-2 left-2 text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-md border backdrop-blur-sm"
        :class="[meta.text, meta.bg, meta.border]"
      >{{ meta.label }}</span>

      <!-- XP -->
      <span
        v-if="xp > 0"
        class="absolute top-2 right-2 flex items-center gap-1 text-[10px] font-bold text-amber-300 bg-black/40 border border-amber-500/20 rounded-md px-1.5 py-0.5 backdrop-blur-sm"
      >
        <UIcon
          name="i-lucide-zap"
          class="w-3 h-3"
        />
        +{{ xp }} XP
      </span>
    </div>

    <div class="p-4">
      <h3 class="text-sm font-bold text-white mb-1 group-hover:text-white/90 transition-colors truncate">
        {{ lab.name }}
      </h3>
      <p
        v-if="lab.description"
        class="text-xs text-white/35 leading-relaxed mb-3 line-clamp-2"
      >
        {{ lab.description }}
      </p>

      <!-- Tags de técnica/categoria -->
      <div
        v-if="chips.length"
        class="flex flex-wrap items-center gap-1.5 mb-3"
      >
        <span
          v-for="chip in chips"
          :key="chip"
          class="text-[10px] font-medium px-1.5 py-0.5 rounded bg-white/[0.04] border border-white/[0.06] text-white/45"
        >{{ chip }}</span>
      </div>

      <!-- Rodapé: solves + botão -->
      <div class="flex items-center justify-between pt-1">
        <div class="flex items-center gap-1 text-[10px] text-white/30">
          <UIcon
            name="i-lucide-flag"
            class="w-3 h-3"
          />
          <span class="tabular-nums">{{ formatSolves(solves) }} resolveram</span>
        </div>
        <span class="inline-flex items-center gap-1 text-[11px] font-bold text-white/60 group-hover:text-white transition-colors">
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
