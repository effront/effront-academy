<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { Note } from '~/types/note'
import { useNotes } from '~/composables/useNotes'
import type { NotesFilter } from '~/composables/useNotes'
import { noteKindMeta } from '~/composables/useNoteMeta'
import { todayIso } from '~/composables/useDaily'

const emit = defineEmits<{ open: [note: Note] }>()

const SEARCH_DEBOUNCE_MS = 300

const q = ref('')
const debouncedQ = ref('')
const activeTag = ref<string | null>(null)
const showArchived = ref(false)

let searchTimer: ReturnType<typeof setTimeout> | null = null
watch(q, (value) => {
  if (searchTimer) clearTimeout(searchTimer)
  searchTimer = setTimeout(() => {
    debouncedQ.value = value.trim()
  }, SEARCH_DEBOUNCE_MS)
})

const filter = computed<NotesFilter>(() => ({
  q: debouncedQ.value || undefined,
  tag: activeTag.value || undefined,
  archived: showArchived.value || undefined
}))

const { notes, pending, refresh, archive, unarchive, exportMarkdown } = useNotes(() => filter.value, 'notes-browser')

const availableTags = computed(() => {
  const set = new Set<string>()
  if (activeTag.value) set.add(activeTag.value)
  for (const note of notes.value) {
    for (const tag of note.tags) set.add(tag)
  }
  return Array.from(set).sort()
})

const hasNotes = computed(() => notes.value.length > 0)

function toggleTag(tag: string) {
  activeTag.value = activeTag.value === tag ? null : tag
}

function bodySnippet(note: Note): string {
  return note.body_raw.replace(/[#*_`>[\]-]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 100)
}

function onArchiveToggle(note: Note) {
  const action = note.archived_at ? unarchive : archive
  action(note.hashid).then(() => refresh()).catch(() => { /* mantem estado atual em erro */ })
}

function downloadMarkdown(content: string) {
  if (!import.meta.client) return
  const blob = new Blob([content], { type: 'text/markdown' })
  const url = URL.createObjectURL(blob)
  const anchor = document.createElement('a')
  anchor.href = url
  anchor.download = `diario-${todayIso()}.md`
  anchor.click()
  URL.revokeObjectURL(url)
}

function exportDiary() {
  exportMarkdown({ kind: 'daily' }).then(downloadMarkdown).catch(() => { /* export opcional */ })
}
</script>

<template>
  <div class="flex flex-col gap-3">
    <!-- Busca + acoes -->
    <div class="flex flex-wrap items-center gap-2">
      <div class="relative min-w-0 flex-1">
        <UIcon
          name="i-lucide-search"
          class="pointer-events-none absolute left-2.5 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-ef-subdued"
        />
        <input
          v-model="q"
          type="search"
          placeholder="Buscar nas suas notas..."
          class="w-full rounded-lg border border-ef-primary bg-ef-container py-1.5 pl-8 pr-3 text-xs text-ef-secondary placeholder:text-ef-hint focus:border-ef-emphasis focus:outline-none"
        >
      </div>
      <button
        type="button"
        class="flex items-center gap-1.5 rounded-lg border px-2.5 py-1.5 text-[11px] font-medium transition-colors"
        :class="showArchived ? 'border-ef-emphasis bg-ef-container text-ef-secondary' : 'border-ef-primary text-ef-hint hover:text-ef-secondary'"
        @click="showArchived = !showArchived"
      >
        <UIcon
          name="i-lucide-archive"
          class="h-3.5 w-3.5"
        />
        Arquivadas
      </button>
      <button
        type="button"
        class="flex items-center gap-1.5 rounded-lg border border-ef-primary px-2.5 py-1.5 text-[11px] font-medium text-ef-hint transition-colors hover:text-ef-secondary"
        @click="exportDiary"
      >
        <UIcon
          name="i-lucide-download"
          class="h-3.5 w-3.5"
        />
        Exportar diário
      </button>
    </div>

    <!-- Chips de tag -->
    <div
      v-if="availableTags.length"
      class="flex flex-wrap gap-1.5"
    >
      <button
        v-for="tag in availableTags"
        :key="tag"
        type="button"
        class="rounded-full border px-2 py-0.5 text-[10px] font-medium transition-colors"
        :class="activeTag === tag ? 'border-emerald-500/40 bg-emerald-500/15 text-emerald-300' : 'border-ef-primary text-ef-hint hover:text-ef-secondary'"
        @click="toggleTag(tag)"
      >
        #{{ tag }}
      </button>
    </div>

    <!-- Lista -->
    <p
      v-if="pending && !hasNotes"
      class="py-6 text-center text-xs text-ef-hint"
    >
      Carregando notas...
    </p>
    <EfEmptyState
      v-else-if="!hasNotes"
      icon="i-lucide-notebook-pen"
      title="Nenhuma nota por aqui"
      :description="showArchived ? 'Você ainda não arquivou nenhuma nota.' : 'Comece anotando nas aulas ou no diário para construir seu segundo cérebro.'"
    />
    <ul
      v-else
      class="flex flex-col gap-2"
    >
      <li
        v-for="note in notes"
        :key="note.hashid"
        class="group flex items-start gap-3 rounded-xl border border-ef-primary bg-ef-container-inset p-3 transition-colors hover:bg-ef-container-hover"
      >
        <UIcon
          :name="noteKindMeta(note.kind).icon"
          class="mt-0.5 h-4 w-4 shrink-0 text-ef-subdued"
        />
        <button
          type="button"
          class="min-w-0 flex-1 text-left"
          @click="emit('open', note)"
        >
          <div class="flex items-center gap-2">
            <span class="truncate text-sm font-medium text-ef-primary">{{ note.title || noteKindMeta(note.kind).label }}</span>
            <span
              v-if="note.archived_at"
              class="rounded border border-ef-primary px-1 py-0.5 text-[9px] uppercase tracking-wider text-ef-hint"
            >arquivada</span>
          </div>
          <p
            v-if="bodySnippet(note)"
            class="mt-0.5 truncate text-xs text-ef-subdued"
          >
            {{ bodySnippet(note) }}
          </p>
          <div
            v-if="note.tags.length"
            class="mt-1 flex flex-wrap gap-1"
          >
            <span
              v-for="tag in note.tags"
              :key="tag"
              class="text-[10px] text-ef-hint"
            >#{{ tag }}</span>
          </div>
        </button>
        <button
          type="button"
          class="shrink-0 rounded-md p-1 text-ef-hint opacity-0 transition-opacity hover:text-ef-secondary group-hover:opacity-100"
          :aria-label="note.archived_at ? 'Desarquivar nota' : 'Arquivar nota'"
          @click="onArchiveToggle(note)"
        >
          <UIcon
            :name="note.archived_at ? 'i-lucide-archive-restore' : 'i-lucide-archive'"
            class="h-4 w-4"
          />
        </button>
      </li>
    </ul>
  </div>
</template>
