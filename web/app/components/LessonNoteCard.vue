<script setup lang="ts">
import { computed, nextTick, ref, watch } from 'vue'
import { useLessonNote } from '~/composables/useLessonNote'
import { useLessonMarkdown } from '~/composables/useLessonMarkdown'
import { useHighlight } from '~/composables/useHighlight'
import { useWikilinkNav } from '~/composables/useWikilinkNav'

const props = defineProps<{
  lessonHashid: string
}>()

const { bodyRaw, status, loaded } = useLessonNote(props.lessonHashid)
const { renderedContent } = useLessonMarkdown(() => bodyRaw.value, { stripFirstH1: false, linkifyWikilinks: true })
const { highlightAllBlocks } = useHighlight()
const { onWikilinkClick } = useWikilinkNav()

type Mode = 'edit' | 'preview'
const mode = ref<Mode>('edit')
const previewRef = ref<HTMLElement | null>(null)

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

// Importacao unica do notepad antigo (localStorage) para a nota do backend,
// so quando a nota do backend carregou vazia.
watch(loaded, (value) => {
  if (!value || !import.meta.client || bodyRaw.value) return
  const legacy = localStorage.getItem(`effront-notepad-${props.lessonHashid}`)
  if (legacy) bodyRaw.value = legacy
}, { immediate: true })

// Destilacao: anexa a referencia [[...]] da nova nota permanente no fim do corpo.
function appendReference(wikilink: string) {
  const sep = !bodyRaw.value || bodyRaw.value.endsWith('\n') ? '' : '\n'
  bodyRaw.value = `${bodyRaw.value}${sep}${wikilink}`
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <div class="flex flex-col overflow-hidden rounded-xl border border-ef-primary bg-ef-container-inset">
      <!-- Cabecalho -->
      <div class="flex items-center justify-between border-b border-ef-secondary bg-ef-container px-3 py-1.5 select-none">
        <div class="flex items-center gap-2">
          <UIcon
            name="i-lucide-notebook-pen"
            class="h-3.5 w-3.5 text-ef-subdued"
          />
          <span class="text-xs font-medium text-ef-subdued">Anotações</span>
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

      <!-- Editor -->
      <div
        v-show="mode === 'edit'"
        class="px-3 py-1"
      >
        <ClientOnly>
          <MarkdownEditor
            v-model="bodyRaw"
            placeholder="Suas anotações em markdown..."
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

      <!-- Preview -->
      <div
        v-show="mode === 'preview'"
        class="px-3 py-2"
      >
        <div
          v-if="renderedContent"
          ref="previewRef"
          class="note-preview"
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

    <BacklinksPanel
      target="lesson"
      :hashid="lessonHashid"
    />
  </div>
</template>

<style scoped>
.note-preview {
  font-size: 12px;
  line-height: 1.65;
  color: var(--ef-text-secondary);
}

.note-preview :deep(h1),
.note-preview :deep(h2),
.note-preview :deep(h3) {
  color: var(--ef-text-primary);
  font-weight: 700;
  margin: 0.6rem 0 0.35rem;
  line-height: 1.3;
}

.note-preview :deep(h1) {
  font-size: 15px;
}

.note-preview :deep(h2) {
  font-size: 14px;
}

.note-preview :deep(h3) {
  font-size: 13px;
}

.note-preview :deep(p) {
  margin: 0.35rem 0;
}

.note-preview :deep(a) {
  color: var(--ef-accent);
  text-decoration: underline;
}

.note-preview :deep(ul),
.note-preview :deep(ol) {
  margin: 0.35rem 0;
  padding-left: 1.1rem;
}

.note-preview :deep(ul) {
  list-style: disc;
}

.note-preview :deep(ol) {
  list-style: decimal;
}

.note-preview :deep(blockquote) {
  border-left: 2px solid var(--ef-border-emphasis);
  padding-left: 0.6rem;
  color: var(--ef-text-subdued);
  margin: 0.4rem 0;
}

.note-preview :deep(:not(pre) > code) {
  background: var(--ef-container);
  border: 1px solid var(--ef-border-secondary);
  border-radius: 4px;
  padding: 0.05rem 0.3rem;
  font-size: 11px;
}

.note-preview :deep(.code-block-wrapper) {
  margin: 0.5rem 0;
  border-radius: 8px;
  overflow: hidden;
}

.note-preview :deep(hr) {
  border: none;
  border-top: 1px solid var(--ef-border-secondary);
  margin: 0.6rem 0;
}
</style>
