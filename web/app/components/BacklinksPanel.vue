<script setup lang="ts">
import { computed } from 'vue'
import type { Backlink } from '~/types/note'
import { useBacklinks } from '~/composables/useBacklinks'
import { noteKindMeta } from '~/composables/useNoteMeta'

const props = withDefaults(defineProps<{
  target: 'note' | 'lesson'
  hashid: string
  heading?: string
}>(), { heading: 'Mencionada em' })

const emit = defineEmits<{ open: [backlink: Backlink] }>()

const { backlinks, pending } = useBacklinks(props.target, () => props.hashid)

const hasBacklinks = computed(() => backlinks.value.length > 0)

// Nota de aula vira link direto pra /aulas/:hashid; demais notas sobem via evento
// 'open' pro hub decidir (a rota de nota solta e de outra onda).
function lessonHref(backlink: Backlink): string | null {
  if (backlink.kind !== 'lesson_note' || !backlink.lesson_hashid) return null
  return `/aulas/${backlink.lesson_hashid}`
}

function onOpen(backlink: Backlink) {
  emit('open', backlink)
}
</script>

<template>
  <section class="rounded-xl border border-ef-primary bg-ef-container-inset">
    <header class="flex items-center gap-2 border-b border-ef-secondary px-3 py-1.5">
      <UIcon
        name="i-lucide-link"
        class="h-3.5 w-3.5 text-ef-subdued"
      />
      <span class="text-xs font-medium text-ef-subdued">{{ heading }}</span>
      <span
        v-if="hasBacklinks"
        class="ml-auto text-[10px] text-ef-hint"
      >{{ backlinks.length }}</span>
    </header>

    <div class="px-2 py-2">
      <p
        v-if="pending && !hasBacklinks"
        class="px-1 py-2 text-[11px] text-ef-hint"
      >
        Carregando referências...
      </p>
      <p
        v-else-if="!hasBacklinks"
        class="px-1 py-2 text-[11px] text-ef-hint"
      >
        Nenhuma nota aponta para aqui ainda.
      </p>
      <ul
        v-else
        class="flex flex-col gap-0.5"
      >
        <li
          v-for="backlink in backlinks"
          :key="backlink.note_hashid"
        >
          <NuxtLink
            v-if="lessonHref(backlink)"
            :to="lessonHref(backlink) ?? ''"
            class="flex items-center gap-2 rounded-md px-2 py-1 text-xs text-ef-secondary transition-colors hover:bg-ef-container-hover hover:text-ef-primary"
          >
            <UIcon
              :name="noteKindMeta(backlink.kind).icon"
              class="h-3.5 w-3.5 shrink-0 text-ef-subdued"
            />
            <span class="truncate">{{ backlink.title || 'Sem título' }}</span>
          </NuxtLink>
          <button
            v-else
            type="button"
            class="flex w-full items-center gap-2 rounded-md px-2 py-1 text-left text-xs text-ef-secondary transition-colors hover:bg-ef-container-hover hover:text-ef-primary"
            @click="onOpen(backlink)"
          >
            <UIcon
              :name="noteKindMeta(backlink.kind).icon"
              class="h-3.5 w-3.5 shrink-0 text-ef-subdued"
            />
            <span class="truncate">{{ backlink.title || 'Sem título' }}</span>
          </button>
        </li>
      </ul>
    </div>
  </section>
</template>
