<script setup lang="ts">
import { computed, nextTick, ref, watch } from 'vue'
import { useDaily } from '~/composables/useDaily'
import { useLessonMarkdown } from '~/composables/useLessonMarkdown'
import { useHighlight } from '~/composables/useHighlight'
import { useWikilinkNav } from '~/composables/useWikilinkNav'

const { date, bodyRaw, status, dailies, isToday, canGoNext, goToDate, prevDay, nextDay, goToday } = useDaily()
const { renderedContent } = useLessonMarkdown(() => bodyRaw.value, { stripFirstH1: false, linkifyWikilinks: true })
const { highlightAllBlocks } = useHighlight()
const { onWikilinkClick } = useWikilinkNav()

type Mode = 'edit' | 'preview'
const mode = ref<Mode>('edit')
const previewRef = ref<HTMLElement | null>(null)

const longFormatter = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: '2-digit', month: 'long', year: 'numeric' })
const shortFormatter = new Intl.DateTimeFormat('pt-BR', { day: '2-digit', month: 'short' })

function formatLong(iso: string): string {
  return longFormatter.format(new Date(`${iso}T00:00:00`))
}

function formatShort(iso: string | null): string {
  if (!iso) return ''
  return shortFormatter.format(new Date(`${iso}T00:00:00`))
}

const statusLabel = computed(() => {
  if (status.value === 'saving') return 'salvando...'
  if (status.value === 'saved') return 'salvo'
  if (status.value === 'error') return 'erro ao salvar'
  return ''
})

function refreshHighlight() {
  if (mode.value !== 'preview' || !previewRef.value) return
  nextTick(() => {
    if (previewRef.value) highlightAllBlocks(previewRef.value)
  }).catch(() => { /* highlight opcional */ })
}

watch([renderedContent, mode], refreshHighlight)

// Destilacao: anexa a referencia [[...]] da nova nota permanente no fim da daily.
function appendReference(wikilink: string) {
  const sep = !bodyRaw.value || bodyRaw.value.endsWith('\n') ? '' : '\n'
  bodyRaw.value = `${bodyRaw.value}${sep}${wikilink}`
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <!-- Editor do dia -->
    <div class="flex min-w-0 flex-1 flex-col overflow-hidden rounded-xl border border-ef-primary bg-ef-container-inset">
      <div class="flex items-center justify-between gap-2 border-b border-ef-secondary bg-ef-container px-3 py-2">
        <div class="flex items-center gap-1">
          <button
            type="button"
            class="rounded-md p-1 text-ef-subdued transition-colors hover:bg-ef-container-hover hover:text-ef-primary"
            aria-label="Dia anterior"
            @click="prevDay"
          >
            <UIcon
              name="i-lucide-chevron-left"
              class="h-4 w-4"
            />
          </button>
          <button
            type="button"
            class="rounded-md p-1 text-ef-subdued transition-colors enabled:hover:bg-ef-container-hover enabled:hover:text-ef-primary disabled:opacity-30"
            aria-label="Próximo dia"
            :disabled="!canGoNext"
            @click="nextDay"
          >
            <UIcon
              name="i-lucide-chevron-right"
              class="h-4 w-4"
            />
          </button>
          <span class="ml-1 text-xs font-medium capitalize text-ef-secondary">{{ formatLong(date) }}</span>
          <button
            v-if="!isToday"
            type="button"
            class="ml-2 rounded-md border border-ef-secondary px-2 py-0.5 text-[10px] font-medium text-ef-hint transition-colors hover:text-ef-secondary"
            @click="goToday"
          >
            Hoje
          </button>
        </div>
        <div class="flex items-center gap-2">
          <span
            v-if="statusLabel"
            class="flex items-center gap-1 text-[10px]"
            :class="status === 'error' ? 'text-red-400/70' : 'text-ef-hint'"
          >
            <span
              class="h-1 w-1 rounded-full"
              :class="status === 'error' ? 'bg-red-400/60' : 'bg-emerald-500/50'"
            />
            {{ statusLabel }}
          </span>
          <div class="flex items-center overflow-hidden rounded-md border border-ef-secondary">
            <button
              type="button"
              class="px-2 py-0.5 text-[10px] font-medium transition-colors"
              :class="mode === 'edit' ? 'bg-white/10 text-ef-primary' : 'text-ef-hint hover:text-ef-secondary'"
              @click="mode = 'edit'"
            >
              Editar
            </button>
            <button
              type="button"
              class="px-2 py-0.5 text-[10px] font-medium transition-colors"
              :class="mode === 'preview' ? 'bg-white/10 text-ef-primary' : 'text-ef-hint hover:text-ef-secondary'"
              @click="mode = 'preview'"
            >
              Visualizar
            </button>
          </div>
        </div>
      </div>

      <div
        v-show="mode === 'edit'"
        class="px-3 py-1"
      >
        <ClientOnly>
          <MarkdownEditor
            v-model="bodyRaw"
            placeholder="O que você aprendeu ou pensou hoje? Use [[ para linkar notas e aulas."
          />
          <template #fallback>
            <div class="min-h-[220px]" />
          </template>
        </ClientOnly>
        <div
          v-if="bodyRaw.trim()"
          class="flex justify-end border-t border-ef-secondary pt-1.5"
        >
          <NoteDistiller
            :source="bodyRaw"
            @reference="appendReference"
          />
        </div>
      </div>

      <div
        v-show="mode === 'preview'"
        class="px-3 py-2"
      >
        <div
          v-if="renderedContent"
          ref="previewRef"
          class="ef-note-preview"
          @click="onWikilinkClick"
        >
          <SanitizedHtml :html="renderedContent" />
        </div>
        <p
          v-else
          class="py-6 text-center text-xs text-ef-hint"
        >
          Nada para visualizar ainda.
        </p>
      </div>
    </div>

    <!-- Lista cronologica -->
    <aside class="w-full shrink-0">
      <div class="rounded-xl border border-ef-primary bg-ef-container-inset">
        <header class="flex items-center gap-2 border-b border-ef-secondary px-3 py-1.5">
          <UIcon
            name="i-lucide-calendar-days"
            class="h-3.5 w-3.5 text-ef-subdued"
          />
          <span class="text-xs font-medium text-ef-subdued">Diário</span>
        </header>
        <div class="max-h-[320px] overflow-y-auto px-2 py-2">
          <p
            v-if="!dailies.length"
            class="px-1 py-2 text-[11px] text-ef-hint"
          >
            Nenhuma entrada ainda.
          </p>
          <ul
            v-else
            class="flex flex-col gap-0.5"
          >
            <li
              v-for="entry in dailies"
              :key="entry.hashid"
            >
              <button
                type="button"
                class="flex w-full items-center justify-between gap-2 rounded-md px-2 py-1 text-left text-xs transition-colors"
                :class="entry.note_date === date ? 'bg-emerald-500/15 text-ef-primary' : 'text-ef-secondary hover:bg-ef-container-hover hover:text-ef-primary'"
                @click="entry.note_date && goToDate(entry.note_date)"
              >
                <span class="truncate">{{ formatShort(entry.note_date) }}</span>
                <span class="truncate text-[10px] text-ef-hint">{{ entry.title }}</span>
              </button>
            </li>
          </ul>
        </div>
      </div>
    </aside>
  </div>
</template>

<style scoped>
.ef-note-preview {
  font-size: 12px;
  line-height: 1.65;
  color: var(--ef-text-secondary);
}

.ef-note-preview :deep(h1),
.ef-note-preview :deep(h2),
.ef-note-preview :deep(h3) {
  color: var(--ef-text-primary);
  font-weight: 700;
  margin: 0.6rem 0 0.35rem;
  line-height: 1.3;
}

.ef-note-preview :deep(p) {
  margin: 0.35rem 0;
}

.ef-note-preview :deep(a) {
  color: var(--ef-accent);
  text-decoration: underline;
}

.ef-note-preview :deep(ul),
.ef-note-preview :deep(ol) {
  margin: 0.35rem 0;
  padding-left: 1.1rem;
}

.ef-note-preview :deep(ul) {
  list-style: disc;
}

.ef-note-preview :deep(ol) {
  list-style: decimal;
}

.ef-note-preview :deep(blockquote) {
  border-left: 2px solid var(--ef-border-emphasis);
  padding-left: 0.6rem;
  color: var(--ef-text-subdued);
  margin: 0.4rem 0;
}
</style>
