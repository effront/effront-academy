<script setup lang="ts">
import { computed, nextTick, onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { definePageMeta, useHead } from '#imports'
import type { Note } from '~/types/note'
import type { GraphLessonSelection } from '~/types/graph'
import { useKnowledgeGraph } from '~/composables/useKnowledgeGraph'
import { useCerebroHub } from '~/composables/useCerebroHub'

definePageMeta({ middleware: 'auth' })

useHead({ title: 'Segundo cérebro - Effront Academy' })

// Area imersiva em tela cheia: o grafo ocupa tudo e as notas/diario moram num
// drawer lateral recolhivel. O grafo (modulos/aulas + notas do aluno) e o hub
// vem dos composables; a pagina so orquestra o layout e a abertura via wikilink.
const { graph, pending, error, refresh, nodeCount, hasNotes } = useKnowledgeGraph()
const { selected, selectedLesson, closeNote, closeLesson, selectLesson, openNote, openByHashid } = useCerebroHub()

const route = useRoute()
const drawerOpen = ref(true)

// Abertura via wikilink: /cerebro?note=<hashid> abre o detalhe daquela nota.
onMounted(() => {
  const noteHashid = route.query.note
  if (typeof noteHashid === 'string' && noteHashid) {
    openFromGraph(noteHashid)
  }
})

const tab = ref('notes')
const tabs = [
  { key: 'notes', label: 'Notas', icon: 'i-lucide-notebook-pen' },
  { key: 'diary', label: 'Diário', icon: 'i-lucide-calendar-days' }
]

const showGraphSkeleton = computed(() => pending.value && nodeCount.value === 0)

// O grafo escuta 'resize' da janela; ao mostrar/esconder o drawer a area dele
// muda de largura sem disparar resize nativo, entao avisamos manualmente.
function pokeGraphResize() {
  nextTick(() => {
    if (import.meta.client) {
      setTimeout(() => window.dispatchEvent(new Event('resize')), 70)
    }
  }).catch(() => { /* resize best-effort */ })
}

function toggleDrawer() {
  drawerOpen.value = !drawerOpen.value
  pokeGraphResize()
}

function ensureDrawer() {
  if (!drawerOpen.value) {
    drawerOpen.value = true
    pokeGraphResize()
  }
}

function openFromGraph(hashid: string) {
  ensureDrawer()
  openByHashid(hashid)
}

function onSelectLesson(lesson: GraphLessonSelection) {
  ensureDrawer()
  selectLesson(lesson)
}

// NotesBrowser entrega a nota inteira; aula navega, nota solta abre o detalhe.
function onBrowserOpen(note: Note) {
  openNote(note)
}

function goToDiary() {
  tab.value = 'diary'
}
</script>

<template>
  <div class="ef-cerebro relative flex h-[calc(100dvh-4rem)] w-full overflow-hidden">
    <!-- Área do grafo -->
    <div class="relative min-w-0 flex-1">
      <!-- Erro -->
      <div
        v-if="error"
        class="flex h-full w-full items-center justify-center p-6"
      >
        <EfCard pad="md">
          <div class="flex flex-col items-center gap-4 text-center">
            <p class="text-sm text-ef-secondary">
              Não foi possível carregar seu segundo cérebro agora.
            </p>
            <UButton
              label="Tentar de novo"
              color="neutral"
              variant="outline"
              size="sm"
              @click="refresh()"
            />
          </div>
        </EfCard>
      </div>

      <template v-else>
        <div
          v-if="showGraphSkeleton"
          class="flex h-full w-full items-center justify-center"
          aria-hidden="true"
        >
          <UIcon
            name="i-lucide-loader-2"
            class="h-5 w-5 animate-spin text-ef-hint"
          />
        </div>
        <ClientOnly v-else>
          <KnowledgeGraph
            :graph="graph"
            @select-note="openFromGraph"
            @select-lesson="onSelectLesson"
          />
          <template #fallback>
            <div class="h-full w-full" />
          </template>
        </ClientOnly>
      </template>

      <!-- Cabeçalho flutuante -->
      <div class="pointer-events-none absolute left-4 top-4 z-10">
        <div class="pointer-events-auto rounded-xl border border-ef-primary bg-ef-container/80 px-4 py-2.5 backdrop-blur">
          <div class="flex items-center gap-2">
            <UIcon
              name="i-lucide-brain"
              class="h-4 w-4 text-ef-subdued"
            />
            <h1 class="text-sm font-bold tracking-tight text-ef-primary">
              Segundo cérebro
            </h1>
          </div>
          <p
            v-if="nodeCount"
            class="mt-0.5 text-[11px] text-ef-hint"
          >
            {{ nodeCount }} nós conectados
          </p>
        </div>
      </div>

      <!-- Abrir painel (quando recolhido) -->
      <button
        v-if="!drawerOpen"
        type="button"
        class="absolute right-4 top-4 z-10 flex items-center gap-1.5 rounded-lg border border-ef-primary bg-ef-container px-3 py-2 text-xs font-medium text-ef-subdued transition-colors hover:text-ef-secondary"
        @click="toggleDrawer"
      >
        <UIcon
          name="i-lucide-panel-right-open"
          class="h-4 w-4"
        />
        Notas e diário
      </button>
    </div>

    <!-- Drawer lateral -->
    <aside
      v-if="drawerOpen"
      class="flex h-full w-full shrink-0 flex-col border-l border-ef-primary bg-ef-surface sm:w-[380px] md:w-[420px]"
    >
      <header class="flex shrink-0 items-center justify-between gap-2 border-b border-ef-primary px-4 py-3">
        <div class="flex items-center gap-2">
          <UIcon
            name="i-lucide-notebook-pen"
            class="h-4 w-4 text-ef-subdued"
          />
          <span class="text-sm font-semibold text-ef-primary">Notas e diário</span>
        </div>
        <button
          type="button"
          aria-label="Recolher painel"
          class="rounded-md p-1 text-ef-subdued transition-colors hover:text-ef-primary"
          @click="toggleDrawer"
        >
          <UIcon
            name="i-lucide-panel-right-close"
            class="h-4 w-4"
          />
        </button>
      </header>

      <div class="min-h-0 flex-1 overflow-y-auto p-4">
        <!-- Detalhe da aula selecionada no grafo -->
        <LessonDetail
          v-if="selectedLesson"
          :lesson="selectedLesson"
          @close="closeLesson"
          @open-note="openByHashid"
        />

        <!-- Detalhe da nota selecionada -->
        <NoteDetail
          v-else-if="selected"
          :note="selected"
          @close="closeNote"
          @open-note="openByHashid"
        />

        <!-- Busca de notas + diario -->
        <template v-else>
          <EfCard
            v-if="!hasNotes && !pending"
            pad="md"
            class="mb-4"
          >
            <div class="flex flex-col gap-3">
              <div class="flex items-center gap-2">
                <UIcon
                  name="i-lucide-sparkles"
                  class="h-4 w-4 text-emerald-400"
                />
                <p class="text-sm font-medium text-ef-primary">
                  Seu segundo cérebro está em branco
                </p>
              </div>
              <p class="text-xs leading-relaxed text-ef-subdued">
                Anote nas aulas ou registre o diário de hoje para começar a conectar ideias ao currículo. As notas aparecem aqui e no grafo.
              </p>
              <UButton
                label="Abrir o diário de hoje"
                color="neutral"
                variant="outline"
                size="sm"
                icon="i-lucide-calendar-days"
                class="self-start"
                @click="goToDiary"
              />
            </div>
          </EfCard>

          <EfTabs
            v-model="tab"
            :items="tabs"
            class="mb-4"
          />
          <NotesBrowser
            v-show="tab === 'notes'"
            @open="onBrowserOpen"
          />
          <DiaryPanel v-show="tab === 'diary'" />
        </template>
      </div>
    </aside>
  </div>
</template>

<style scoped>
.ef-cerebro {
  background-color: var(--ef-graph-canvas);
}
</style>
