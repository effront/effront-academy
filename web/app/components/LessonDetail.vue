<script setup lang="ts">
import { computed } from 'vue'
import { navigateTo } from '#app'
import type { Backlink } from '~/types/note'
import type { GraphLessonSelection, LessonStage } from '~/types/graph'

// Detalhe de uma aula aberta a partir do grafo: titulo, estagio de dominio,
// botao pra abrir a aula e as notas que a mencionam (backlinks). Sem acesso por
// indice dinamico em Record: o estagio vira rotulo/cor via Map.
const props = defineProps<{ lesson: GraphLessonSelection }>()
const emit = defineEmits<{ 'close': [], 'open-note': [hashid: string] }>()

const stageMeta = new Map<LessonStage, { label: string, color: string }>([
  ['not_started', { label: 'Não iniciada', color: 'var(--ef-graph-stage-not-started-border)' }],
  ['in_progress', { label: 'Em progresso', color: 'var(--ef-graph-stage-in-progress)' }],
  ['completed', { label: 'Concluída', color: 'var(--ef-graph-stage-completed)' }],
  ['mastered', { label: 'Dominada', color: 'var(--ef-graph-stage-mastered)' }]
])

const fallbackMeta = { label: 'Não iniciada', color: 'var(--ef-graph-stage-not-started-border)' }
const meta = computed(() => stageMeta.get(props.lesson.stage) ?? fallbackMeta)

function openLesson() {
  navigateTo(`/aulas/${props.lesson.hashid}`)
}

function onBacklinkOpen(backlink: Backlink) {
  emit('open-note', backlink.note_hashid)
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <div class="overflow-hidden rounded-xl border border-ef-primary bg-ef-container-inset">
      <div class="flex items-start justify-between gap-2 border-b border-ef-secondary bg-ef-container px-3 py-2">
        <div class="flex min-w-0 items-center gap-2">
          <UIcon
            name="i-lucide-book-open"
            class="h-3.5 w-3.5 shrink-0 text-ef-subdued"
          />
          <span class="truncate text-xs font-semibold text-ef-primary">{{ lesson.label }}</span>
        </div>
        <button
          type="button"
          aria-label="Fechar"
          class="rounded-md p-1 text-ef-hint transition-colors hover:text-ef-secondary"
          @click="emit('close')"
        >
          <UIcon
            name="i-lucide-x"
            class="h-4 w-4"
          />
        </button>
      </div>

      <div class="flex flex-col gap-3 px-3 py-3">
        <div class="flex items-center gap-2">
          <span
            class="h-2.5 w-2.5 rounded-full border"
            :style="{ backgroundColor: meta.color, borderColor: meta.color }"
          />
          <span class="text-[11px] font-medium text-ef-subdued">{{ meta.label }}</span>
        </div>

        <UButton
          label="Abrir aula"
          color="neutral"
          variant="outline"
          size="sm"
          icon="i-lucide-arrow-up-right"
          class="self-start"
          @click="openLesson"
        />

        <p class="text-[11px] leading-relaxed text-ef-hint">
          Abra a aula para ver o conteúdo e suas anotações. Duplo-clique no nó do grafo também abre direto.
        </p>
      </div>
    </div>

    <BacklinksPanel
      target="lesson"
      :hashid="lesson.hashid"
      @open="onBacklinkOpen"
    />
  </div>
</template>
