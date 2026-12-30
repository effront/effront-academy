<script setup lang="ts">
import { computed, nextTick, ref, watch } from 'vue'
import type { Backlink, Note } from '~/types/note'
import { useNotes } from '~/composables/useNotes'
import { noteKindMeta } from '~/composables/useNoteMeta'
import { useLessonMarkdown } from '~/composables/useLessonMarkdown'
import { useHighlight } from '~/composables/useHighlight'
import { useWikilinkNav } from '~/composables/useWikilinkNav'

const props = defineProps<{ note: Note }>()
const emit = defineEmits<{ 'close': [], 'open-note': [hashid: string] }>()

const { update } = useNotes()
const { highlightAllBlocks } = useHighlight()
const { onWikilinkClick } = useWikilinkNav()

const SAVE_DEBOUNCE_MS = 800
type Mode = 'edit' | 'preview'
type Status = 'idle' | 'saving' | 'saved' | 'error'

const bodyRaw = ref(props.note.body_raw)
const title = ref(props.note.title ?? '')
const mode = ref<Mode>('edit')
const status = ref<Status>('idle')
const previewRef = ref<HTMLElement | null>(null)

const { renderedContent } = useLessonMarkdown(() => bodyRaw.value, { stripFirstH1: false, linkifyWikilinks: true })
const meta = computed(() => noteKindMeta(props.note.kind))

const statusLabel = computed(() => {
  if (status.value === 'saving') return 'salvando...'
  if (status.value === 'saved') return 'salvo'
  if (status.value === 'error') return 'erro ao salvar'
  return ''
})

let timer: ReturnType<typeof setTimeout> | null = null

function persist() {
  status.value = 'saving'
  update(props.note.hashid, { body_raw: bodyRaw.value, title: title.value.trim() || undefined })
    .then(() => { status.value = 'saved' })
    .catch(() => { status.value = 'error' })
}

function scheduleSave() {
  if (timer) clearTimeout(timer)
  timer = setTimeout(persist, SAVE_DEBOUNCE_MS)
}

// Troca de nota selecionada: recarrega os buffers sem disparar autosave.
watch(() => props.note.hashid, () => {
  if (timer) clearTimeout(timer)
  bodyRaw.value = props.note.body_raw
  title.value = props.note.title ?? ''
  status.value = 'idle'
  mode.value = 'edit'
})

watch([bodyRaw, title], () => {
  if (bodyRaw.value === props.note.body_raw && title.value === (props.note.title ?? '')) return
  scheduleSave()
})

function refreshHighlight() {
  if (mode.value !== 'preview' || !previewRef.value) return
  nextTick(() => {
    if (previewRef.value) highlightAllBlocks(previewRef.value)
  }).catch(() => { /* highlight opcional */ })
}

watch([renderedContent, mode], refreshHighlight)

function appendReference(wikilink: string) {
  const sep = !bodyRaw.value || bodyRaw.value.endsWith('\n') ? '' : '\n'
  bodyRaw.value = `${bodyRaw.value}${sep}${wikilink}`
}

function onBacklinkOpen(backlink: Backlink) {
  emit('open-note', backlink.note_hashid)
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <div class="flex flex-col overflow-hidden rounded-xl border border-ef-primary bg-ef-container-inset">
      <!-- Cabecalho -->
      <div class="flex items-center justify-between gap-2 border-b border-ef-secondary bg-ef-container px-3 py-1.5">
        <div class="flex min-w-0 items-center gap-2">
          <UIcon
            :name="meta.icon"
            class="h-3.5 w-3.5 shrink-0 text-ef-subdued"
          />
          <input
            v-model="title"
            type="text"
            :placeholder="`Título da ${meta.label}`"
            class="min-w-0 flex-1 bg-transparent text-xs font-medium text-ef-primary placeholder:text-ef-hint focus:outline-none"
          >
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
          <button
            type="button"
            class="rounded-md p-1 text-ef-hint transition-colors hover:text-ef-secondary"
            aria-label="Fechar nota"
            @click="emit('close')"
          >
            <UIcon
              name="i-lucide-x"
              class="h-4 w-4"
            />
          </button>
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
            placeholder="Escreva em markdown. Use [[ para linkar notas e aulas."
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

    <BacklinksPanel
      target="note"
      :hashid="note.hashid"
      @open="onBacklinkOpen"
    />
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
