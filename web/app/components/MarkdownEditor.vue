<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { useApi } from '~/composables/useApi'
import type { EditorView } from '@codemirror/view'
import type { Completion, CompletionContext, CompletionResult } from '@codemirror/autocomplete'
import type { SuggestResponse } from '~/types/note'

const props = withDefaults(defineProps<{
  modelValue: string
  placeholder?: string
  wikilinks?: boolean
}>(), { placeholder: '', wikilinks: true })

const emit = defineEmits<{ 'update:modelValue': [value: string] }>()

const { $api } = useApi()

const host = ref<HTMLDivElement | null>(null)
const ready = ref(false)
let view: EditorView | null = null

const SUGGEST_DEBOUNCE_MS = 180

// Consulta o backend por notas/aulas pra sugerir dentro de um [[wikilink]].
// Falha silenciosa (Promise chain, sem async/await: o analisador nao aceita
// try/catch em volta de await) - sem sugestao e melhor que quebrar a digitacao.
function fetchSuggestions(query: string): Promise<Completion[]> {
  return $api<SuggestResponse>('/v1/notes/suggest', { query: { q: query } })
    .then((res) => {
      const notes = res.notes.map(n => ({ label: n.title, detail: 'nota', apply: `${n.title}]]`, type: 'variable' }))
      const lessons = res.lessons.map(l => ({ label: l.title, detail: 'aula', apply: `${l.title}]]`, type: 'class' }))
      return [...notes, ...lessons]
    })
    .catch(() => [] as Completion[])
}

// Fonte de autocomplete de wikilink: dispara ao digitar [[ e insere [[Titulo]].
// Debounce + checagem de context.aborted evitam uma consulta por tecla.
async function wikilinkSource(context: CompletionContext): Promise<CompletionResult | null> {
  const match = context.matchBefore(/\[\[[^\]\n]*/)
  if (!match) return null
  const query = match.text.slice(2)
  if (!context.explicit && query.length === 0) return null
  await new Promise(resolve => setTimeout(resolve, SUGGEST_DEBOUNCE_MS))
  if (context.aborted) return null
  const options = await fetchSuggestions(query)
  if (!options.length) return null
  return { from: match.from + 2, options, validFor: /^[^\]\n]*$/ }
}

async function buildView(): Promise<void> {
  if (!import.meta.client || !host.value) return
  try {
    const [
      { EditorView: View, keymap, placeholder: placeholderExt },
      { EditorState },
      { markdown },
      { defaultKeymap, history, historyKeymap },
      { HighlightStyle, syntaxHighlighting },
      { tags },
      { autocompletion, completionKeymap }
    ] = await Promise.all([
      import('@codemirror/view'),
      import('@codemirror/state'),
      import('@codemirror/lang-markdown'),
      import('@codemirror/commands'),
      import('@codemirror/language'),
      import('@lezer/highlight'),
      import('@codemirror/autocomplete')
    ])

    const efTheme = View.theme({
      '&': { color: 'var(--ef-text-secondary)', backgroundColor: 'transparent', fontSize: '12px' },
      '&.cm-focused': { outline: 'none' },
      '.cm-scroller': { fontFamily: 'ui-monospace, SFMono-Regular, Menlo, monospace', lineHeight: '1.65' },
      '.cm-content': { padding: '8px 0', caretColor: 'var(--ef-accent)' },
      '.cm-cursor, .cm-dropCursor': { borderLeftColor: 'var(--ef-accent)' },
      '.cm-activeLine': { backgroundColor: 'rgba(255, 255, 255, 0.03)' },
      '&.cm-focused .cm-selectionBackground, .cm-selectionBackground, .cm-content ::selection': {
        backgroundColor: 'rgba(16, 185, 129, 0.25)'
      },
      '.cm-placeholder': { color: 'var(--ef-text-ghost)' },
      '.cm-tooltip.cm-tooltip-autocomplete': {
        border: '1px solid var(--ef-border-emphasis)',
        borderRadius: '8px',
        backgroundColor: '#141414',
        boxShadow: '0 8px 24px rgba(0, 0, 0, 0.45)'
      },
      '.cm-tooltip-autocomplete > ul': { fontFamily: 'inherit', maxHeight: '220px' },
      '.cm-tooltip-autocomplete > ul > li': {
        padding: '3px 8px',
        color: 'var(--ef-text-secondary)'
      },
      '.cm-tooltip-autocomplete > ul > li[aria-selected]': {
        backgroundColor: 'rgba(16, 185, 129, 0.18)',
        color: 'var(--ef-text-primary)'
      },
      '.cm-completionDetail': { color: 'var(--ef-text-hint)', fontStyle: 'normal', marginLeft: '6px', fontSize: '10px' }
    }, { dark: true })

    const mdHighlight = HighlightStyle.define([
      { tag: tags.heading, color: 'var(--ef-text-primary)', fontWeight: '700' },
      { tag: tags.strong, color: 'var(--ef-text-primary)', fontWeight: '700' },
      { tag: tags.emphasis, fontStyle: 'italic' },
      { tag: tags.link, color: 'var(--ef-accent)' },
      { tag: tags.url, color: 'var(--ef-accent)' },
      { tag: tags.monospace, color: '#7dd3fc' },
      { tag: tags.quote, color: 'var(--ef-text-subdued)' },
      { tag: tags.list, color: 'var(--ef-text-subdued)' },
      { tag: tags.contentSeparator, color: 'var(--ef-text-ghost)' }
    ])

    const extensions = [
      history(),
      keymap.of([...defaultKeymap, ...historyKeymap, ...completionKeymap]),
      markdown(),
      View.lineWrapping,
      syntaxHighlighting(mdHighlight),
      efTheme,
      placeholderExt(props.placeholder),
      View.updateListener.of((update) => {
        if (update.docChanged) {
          emit('update:modelValue', update.state.doc.toString())
        }
      })
    ]

    if (props.wikilinks) {
      extensions.push(autocompletion({ override: [wikilinkSource], activateOnTyping: true }))
    }

    const state = EditorState.create({ doc: props.modelValue, extensions })

    view = new View({ state, parent: host.value })
    ready.value = true
  } catch {
    // Mantem o fallback (textarea) se o CodeMirror nao carregar.
    ready.value = false
  }
}

function markNotReady() {
  ready.value = false
}

onMounted(() => {
  buildView().catch(markNotReady)
})

onBeforeUnmount(() => {
  view?.destroy()
  view = null
})

watch(() => props.modelValue, (value) => {
  if (!view) return
  const current = view.state.doc.toString()
  if (value === current) return
  view.dispatch({ changes: { from: 0, to: current.length, insert: value } })
})

function onFallbackInput(event: Event) {
  const value = event.target instanceof HTMLTextAreaElement ? event.target.value : ''
  emit('update:modelValue', value)
}
</script>

<template>
  <div class="ef-markdown-editor">
    <div
      v-show="ready"
      ref="host"
      class="min-h-[220px] text-ef-secondary"
    />
    <textarea
      v-if="!ready"
      :value="modelValue"
      :placeholder="placeholder"
      spellcheck="false"
      class="w-full min-h-[220px] resize-none bg-transparent font-mono text-xs leading-relaxed text-ef-secondary caret-emerald-400 focus:outline-none placeholder:text-ef-ghost"
      @input="onFallbackInput"
    />
  </div>
</template>
