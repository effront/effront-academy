<script setup lang="ts">
// Card de consistencia: sequencia atual em destaque, heatmap das 12 semanas e um
// rodape com recorde, freezes e o estado textual sutil da sequencia.
import { computed } from 'vue'
import type { ProgressStreak, ProgressActivity } from '~/types/progress'

const props = defineProps<{
  streak: ProgressStreak
  activity: ProgressActivity
}>()

const currentLabel = computed(() =>
  props.streak.current === 1 ? 'dia seguido' : 'dias seguidos'
)

const statusText = computed(() => {
  switch (props.streak.status) {
    case 'active': return 'Em dia'
    case 'frozen': return 'Congelado hoje'
    case 'pending': return 'Pratique hoje para manter'
    default: return 'Comece uma sequência hoje'
  }
})

const statusTone = computed(() => {
  switch (props.streak.status) {
    case 'active': return 'text-emerald-400'
    case 'frozen': return 'text-amber-400'
    case 'pending': return 'text-ef-secondary'
    default: return 'text-ef-subdued'
  }
})
</script>

<template>
  <EfCard pad="md">
    <div class="flex items-start justify-between gap-3 mb-4">
      <h3 class="text-sm font-semibold text-ef-primary">
        Consistência
      </h3>
      <span
        class="text-[11px] font-medium"
        :class="statusTone"
      >
        {{ statusText }}
      </span>
    </div>

    <div class="flex items-baseline gap-2 mb-5">
      <UIcon
        name="i-lucide-flame"
        class="w-7 h-7 text-emerald-400 self-center"
      />
      <span class="text-4xl font-bold text-ef-primary tabular-nums leading-none">
        {{ streak.current }}
      </span>
      <span class="text-sm text-ef-subdued">
        {{ currentLabel }}
      </span>
    </div>

    <EfHeatmapCard :activity="activity" />

    <div class="flex items-center gap-4 mt-4 pt-4 border-t border-ef-primary text-xs text-ef-subdued">
      <span class="inline-flex items-center gap-1.5">
        <UIcon
          name="i-lucide-trophy"
          class="w-3.5 h-3.5 text-ef-hint"
        />
        recorde <span class="text-ef-secondary tabular-nums">{{ streak.longest }}</span>
      </span>
      <span class="inline-flex items-center gap-1.5">
        <UIcon
          name="i-lucide-snowflake"
          class="w-3.5 h-3.5 text-ef-hint"
        />
        freezes <span class="text-ef-secondary tabular-nums">{{ streak.freezes_available }}</span>
      </span>
    </div>
  </EfCard>
</template>
