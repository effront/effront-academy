<script setup lang="ts">
import { onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { navigateTo } from '#app'
import type cytoscape from 'cytoscape'
import type { GraphLessonSelection, GraphNode, KnowledgeGraph, LessonStage } from '~/types/graph'
import type { NoteKind } from '~/types/note'

// Grafo do segundo cerebro no estilo Obsidian: layout organico force-directed
// (cytoscape + fcose), no do tamanho proporcional as conexoes, realce da
// vizinhanca no hover e tooltip com o titulo completo. Render client-only: as
// libs so entram dentro de onMounted sob import.meta.client, com <ClientOnly> na
// pagina. Sem acesso dinamico por indice em Record (Map/seletor pros estilos).
const props = defineProps<{ graph: KnowledgeGraph }>()
const emit = defineEmits<{
  'select-note': [hashid: string]
  'select-lesson': [lesson: GraphLessonSelection]
}>()

const host = ref<HTMLDivElement | null>(null)
const ready = ref(false)

const tooltip = reactive({ show: false, text: '', meta: '', x: 0, y: 0 })

// Legenda do anel de progresso: a cor do no vem da trilha, o anel mostra o
// estagio. Constante estatica (cor via var() do token, sem hex cru).
const stageLegend = [
  { label: 'Não iniciada', color: 'var(--ef-graph-stage-not-started-border)', width: '1px' },
  { label: 'Em progresso', color: 'var(--ef-graph-stage-in-progress)', width: '2px' },
  { label: 'Concluída', color: 'var(--ef-graph-stage-mastered)', width: '2px' },
  { label: 'Dominada', color: 'var(--ef-graph-stage-mastered)', width: '3px' }
]

const typeLabels = new Map<string, string>([
  ['module', 'Módulo'],
  ['lesson', 'Aula'],
  ['note', 'Nota']
])

let cy: cytoscape.Core | null = null
let fcoseRegistered = false

// Nomes dos tokens de cor do grafo (sem o prefixo --). Lidos do CSS para nao
// cravar hex no componente; o canvas do cytoscape nao resolve var() sozinho.
const COLOR_TOKENS = [
  'ef-graph-canvas', 'ef-graph-label', 'ef-graph-label-dim',
  'ef-graph-edge-structural', 'ef-graph-edge-path',
  'ef-graph-edge-prerequisite', 'ef-graph-edge-wikilink',
  'ef-graph-module-bg', 'ef-graph-module-border',
  'ef-graph-stage-not-started', 'ef-graph-stage-not-started-border',
  'ef-graph-stage-in-progress', 'ef-graph-stage-completed', 'ef-graph-stage-mastered',
  'ef-graph-note-daily', 'ef-graph-note-lesson-note', 'ef-graph-note-permanent',
  'ef-graph-cluster-0', 'ef-graph-cluster-1', 'ef-graph-cluster-2', 'ef-graph-cluster-3',
  'ef-graph-cluster-4', 'ef-graph-cluster-5', 'ef-graph-cluster-6', 'ef-graph-cluster-7',
  'ef-graph-cluster-8', 'ef-graph-cluster-9', 'ef-graph-cluster-10', 'ef-graph-cluster-11'
] as const

// Fallback neutro quando um token de cor nao resolve (ex.: SSR sem CSS).
const FALLBACK_COLOR = '#8b93a7'
const CLUSTER_COUNT = 12

// Resolve cada token numa cor normalizada rgb()/rgba() via a cor computada de um
// elemento sonda. getPropertyValue devolve o valor BRUTO do CSS, que o build de
// prod minifica; o canvas do cytoscape nao parseia toda forma minificada e, ao
// receber uma cor invalida, mantem o fillStyle padrao (preto) - por isso o texto
// ficava preto so em prod. A cor computada de 'color' e sempre canvas-safe.
function resolveColors(): Map<string, string> {
  const map = new Map<string, string>()
  if (!import.meta.client) return map
  const probe = document.createElement('span')
  probe.style.display = 'none'
  document.body.appendChild(probe)
  try {
    for (const name of COLOR_TOKENS) {
      probe.style.color = ''
      probe.style.color = `var(--${name}, transparent)`
      const resolved = getComputedStyle(probe).color.trim()
      // Token ausente resolve pra transparente: ignora e deixa o get() cair no
      // fallback, em vez de herdar a cor do body.
      if (resolved && resolved !== 'rgba(0, 0, 0, 0)') map.set(name, resolved)
    }
  } finally {
    probe.remove()
  }
  return map
}

// variant guia o seletor de estilo do cytoscape (node[variant = "..."]), evitando
// qualquer acesso por indice dinamico a um Record de cores.
function nodeVariant(node: GraphNode): string {
  if (node.type === 'module') return 'module'
  if (node.type === 'lesson') return `lesson-${node.stage ?? 'not_started'}`
  return `note-${node.kind ?? 'permanent'}`
}

// Grau de cada no (quantas arestas o tocam). Vira o tamanho do no, igual ao
// Obsidian: hubs com muitas conexoes ficam maiores e puxam o olhar.
function degreeMap(graph: KnowledgeGraph): Map<string, number> {
  const deg = new Map<string, number>()
  for (const edge of graph.edges) {
    deg.set(edge.from, (deg.get(edge.from) ?? 0) + 1)
    deg.set(edge.to, (deg.get(edge.to) ?? 0) + 1)
  }
  return deg
}

function sizeFor(type: string, degree: number): number {
  const base = type === 'module' ? 20 : 11
  const grown = base + Math.sqrt(degree) * 5
  return Math.min(grown, 56)
}

// Posicoes salvas por no: o usuario pode arrastar e o layout fica igual ao
// reabrir a pagina, no estilo Obsidian (que guarda o arranjo do grafo). A chave
// e global por navegador; o grafo ja e por usuario (vem da sessao).
const POSITIONS_KEY = 'ef-cerebro-graph-positions'

type GraphPosition = { x: number, y: number }

// Narrowing a partir de unknown: o JSON do storage pode ter qualquer formato,
// entao validamos x/y de verdade (sem assumir o tipo salvo).
function isPosition(value: unknown): value is GraphPosition {
  if (typeof value !== 'object' || value === null) return false
  const obj = value as Record<string, unknown>
  return typeof obj.x === 'number' && typeof obj.y === 'number'
}

function loadPositions(): Map<string, GraphPosition> {
  const map = new Map<string, GraphPosition>()
  if (!import.meta.client) return map
  try {
    const raw = window.localStorage.getItem(POSITIONS_KEY)
    if (!raw) return map
    const parsed = JSON.parse(raw) as Record<string, unknown>
    for (const [id, value] of Object.entries(parsed)) {
      if (isPosition(value)) map.set(id, { x: value.x, y: value.y })
    }
  } catch {
    // JSON invalido ou storage indisponivel: comeca sem posicoes salvas.
    return map
  }
  return map
}

function savePositions(): void {
  if (!import.meta.client || !cy) return
  const entries = cy.nodes().map((node): [string, GraphPosition] => {
    const pos = node.position()
    return [String(node.id()), { x: pos.x, y: pos.y }]
  })
  try {
    window.localStorage.setItem(POSITIONS_KEY, JSON.stringify(Object.fromEntries(entries)))
  } catch {
    // Storage cheio ou bloqueado: o grafo so nao vai lembrar o arranjo.
  }
}

// Todos os nos atuais tem posicao salva? So ai da pra restaurar exato (preset).
function allPositioned(graph: KnowledgeGraph, positions: Map<string, GraphPosition>): boolean {
  return graph.nodes.length > 0 && graph.nodes.every(node => positions.has(node.id))
}

// Paleta de cluster lida dos tokens, na ordem dos indices.
function clusterPalette(colors: Map<string, string>): string[] {
  const palette: string[] = []
  for (let i = 0; i < CLUSTER_COUNT; i += 1) {
    palette.push(colors.get(`ef-graph-cluster-${i}`) ?? FALLBACK_COLOR)
  }
  return palette
}

// Cada aula pertence a um modulo pela aresta module_lesson; mapeia aula -> modulo.
function lessonModuleMap(graph: KnowledgeGraph): Map<string, string> {
  const moduleIds = new Set(graph.nodes.filter(node => node.type === 'module').map(node => node.id))
  const map = new Map<string, string>()
  for (const edge of graph.edges) {
    if (edge.type !== 'module_lesson') continue
    const fromIsModule = moduleIds.has(edge.from)
    const moduleId = fromIsModule ? edge.from : edge.to
    const lessonId = fromIsModule ? edge.to : edge.from
    if (moduleIds.has(moduleId)) map.set(lessonId, moduleId)
  }
  return map
}

// Cor estavel por modulo: uma cor do palette por ordem de aparicao no grafo.
function moduleColorMap(graph: KnowledgeGraph, palette: string[]): Map<string, string> {
  const map = new Map<string, string>()
  let index = 0
  for (const node of graph.nodes) {
    if (node.type !== 'module') continue
    map.set(node.id, palette[index % palette.length] ?? FALLBACK_COLOR)
    index += 1
  }
  return map
}

// Cor da nota pelo tipo (sem acesso dinamico por indice, pra passar no Codacy).
function noteColor(kind: NoteKind | undefined, colors: Map<string, string>): string {
  if (kind === 'daily') return colors.get('ef-graph-note-daily') ?? FALLBACK_COLOR
  if (kind === 'lesson_note') return colors.get('ef-graph-note-lesson-note') ?? FALLBACK_COLOR
  return colors.get('ef-graph-note-permanent') ?? FALLBACK_COLOR
}

// Cor do no: modulo e aula herdam a cor do cluster; nota usa a cor do seu tipo.
function nodeColor(
  node: GraphNode,
  modColors: Map<string, string>,
  lessonMod: Map<string, string>,
  colors: Map<string, string>
): string {
  if (node.type === 'module') return modColors.get(node.id) ?? FALLBACK_COLOR
  if (node.type === 'lesson') {
    const moduleId = lessonMod.get(node.id)
    const color = moduleId ? modColors.get(moduleId) : undefined
    return color ?? FALLBACK_COLOR
  }
  return noteColor(node.kind, colors)
}

function toElements(graph: KnowledgeGraph, positions: Map<string, GraphPosition>, colors: Map<string, string>): cytoscape.ElementDefinition[] {
  const ids = new Set(graph.nodes.map(node => node.id))
  const deg = degreeMap(graph)
  const palette = clusterPalette(colors)
  const lessonMod = lessonModuleMap(graph)
  const modColors = moduleColorMap(graph, palette)
  const nodes: cytoscape.ElementDefinition[] = graph.nodes.map((node) => {
    const def: cytoscape.ElementDefinition = {
      data: {
        id: node.id,
        label: node.label,
        variant: nodeVariant(node),
        kind: node.type,
        hashid: node.hashid ?? '',
        stage: node.stage ?? '',
        color: nodeColor(node, modColors, lessonMod, colors),
        size: sizeFor(node.type, deg.get(node.id) ?? 0)
      }
    }
    const saved = positions.get(node.id)
    if (saved) def.position = { x: saved.x, y: saved.y }
    return def
  })
  const edges: cytoscape.ElementDefinition[] = graph.edges
    .filter(edge => ids.has(edge.from) && ids.has(edge.to))
    .map((edge, index) => ({
      data: { id: `edge-${index}`, source: edge.from, target: edge.to, etype: edge.type }
    }))
  return [...nodes, ...edges]
}

// Anel (borda) por estagio de progresso: a cor do no vem do cluster (data(color)),
// e o estagio so muda a borda e a opacidade do preenchimento.
function stageStyle(selector: string, border: string, borderWidth: number, fillOpacity: number): cytoscape.StylesheetStyle {
  return { selector, style: { 'border-color': border, 'border-width': borderWidth, 'background-opacity': fillOpacity } }
}

function nodeBaseStyle(colors: Map<string, string>): cytoscape.StylesheetStyle[] {
  const get = (name: string) => colors.get(name) ?? FALLBACK_COLOR
  return [
    {
      selector: 'node',
      style: {
        'label': 'data(label)', 'color': get('ef-graph-label-dim'),
        'background-color': 'data(color)', 'border-color': 'data(color)',
        'font-size': 11, 'min-zoomed-font-size': 11, 'text-opacity': 0.85,
        'text-valign': 'bottom', 'text-halign': 'center', 'text-margin-y': 5,
        'text-wrap': 'ellipsis', 'text-max-width': '120px',
        'text-outline-width': 2, 'text-outline-color': get('ef-graph-canvas'),
        'width': 'data(size)', 'height': 'data(size)', 'border-width': 1,
        'transition-property': 'opacity, background-color, border-color',
        'transition-duration': 0.18
      }
    },
    {
      selector: 'node[kind = "module"]',
      style: {
        'shape': 'round-rectangle',
        'border-color': get('ef-graph-module-border'), 'background-opacity': 0.92,
        'border-width': 2, 'color': get('ef-graph-label'), 'font-weight': 600,
        'min-zoomed-font-size': 7
      }
    },
    { selector: 'node[kind = "note"]', style: { shape: 'diamond' } }
  ]
}

function nodeColorStyle(colors: Map<string, string>): cytoscape.StylesheetStyle[] {
  const get = (name: string) => colors.get(name) ?? FALLBACK_COLOR
  return [
    stageStyle('node[variant = "lesson-not_started"]', get('ef-graph-stage-not-started-border'), 1, 0.5),
    stageStyle('node[variant = "lesson-in_progress"]', get('ef-graph-stage-in-progress'), 2.5, 0.92),
    stageStyle('node[variant = "lesson-completed"]', get('ef-graph-stage-mastered'), 2.5, 1),
    stageStyle('node[variant = "lesson-mastered"]', get('ef-graph-stage-mastered'), 3.5, 1)
  ]
}

function edgeStyle(colors: Map<string, string>): cytoscape.StylesheetStyle[] {
  const get = (name: string) => colors.get(name) ?? '#555'
  return [
    {
      selector: 'edge',
      style: {
        'width': 1, 'curve-style': 'straight', 'line-color': get('ef-graph-edge-structural'),
        'opacity': 0.55,
        'transition-property': 'opacity, line-color', 'transition-duration': 0.18
      }
    },
    { selector: 'edge[etype = "prerequisite"]', style: { 'width': 1.4, 'line-color': get('ef-graph-edge-prerequisite') } },
    { selector: 'edge[etype = "path_sequence"]', style: { 'width': 0.8, 'line-color': get('ef-graph-edge-path') } },
    { selector: 'edge[etype = "wikilink"]', style: { 'width': 1.3, 'line-color': get('ef-graph-edge-wikilink') } }
  ]
}

function interactionStyle(colors: Map<string, string>): cytoscape.StylesheetStyle[] {
  const get = (name: string) => colors.get(name) ?? '#555'
  return [
    { selector: '.ef-faded', style: { 'opacity': 0.08, 'text-opacity': 0 } },
    { selector: 'edge.ef-faded', style: { opacity: 0.03 } },
    {
      selector: 'node.ef-hl',
      style: {
        'color': get('ef-graph-label'), 'text-opacity': 1,
        'min-zoomed-font-size': 0, 'font-size': 13, 'z-index': 999
      }
    },
    { selector: 'edge.ef-hl', style: { opacity: 0.9 } },
    { selector: 'node:selected', style: { 'border-color': get('ef-graph-stage-mastered'), 'border-width': 3 } }
  ]
}

function buildStylesheet(colors: Map<string, string>): cytoscape.StylesheetStyle[] {
  return [
    ...nodeBaseStyle(colors),
    ...nodeColorStyle(colors),
    ...edgeStyle(colors),
    ...interactionStyle(colors)
  ]
}

function presetLayout(): cytoscape.LayoutOptions {
  const opts = { name: 'preset', fit: true, padding: 36, animate: false }
  return opts as unknown as cytoscape.LayoutOptions
}

// hasSeed: ja temos alguma posicao salva, entao nao randomiza (usa o que existe
// como semente e so acomoda os nos novos). allKnown: todos tem posicao, da pra
// restaurar o arranjo exato com preset, sem reorganizar nada.
function layoutOptions(hasSeed: boolean, allKnown: boolean): cytoscape.LayoutOptions {
  if (allKnown) return presetLayout()
  const opts = {
    name: 'fcose',
    quality: 'default',
    animate: true,
    animationDuration: 600,
    randomize: !hasSeed,
    fit: true,
    padding: 36,
    nodeSeparation: 90,
    idealEdgeLength: 58,
    nodeRepulsion: 7000,
    gravity: 0.3,
    gravityRange: 3.6,
    numIter: 2500,
    packComponents: true
  }
  return opts as unknown as cytoscape.LayoutOptions
}

function highlightNeighborhood(node: cytoscape.NodeSingular): void {
  if (!cy) return
  const near = node.closedNeighborhood()
  cy.elements().addClass('ef-faded')
  near.removeClass('ef-faded').addClass('ef-hl')
}

function showTooltip(node: cytoscape.NodeSingular): void {
  const pos = node.renderedPosition()
  tooltip.text = String(node.data('label'))
  tooltip.meta = typeLabels.get(String(node.data('kind'))) ?? ''
  tooltip.x = pos.x
  tooltip.y = pos.y - Number(node.data('size')) / 2 - 10
  tooltip.show = true
}

function onNodeOver(evt: cytoscape.EventObject): void {
  highlightNeighborhood(evt.target)
  showTooltip(evt.target)
}

function clearHighlight(): void {
  cy?.elements().removeClass('ef-faded ef-hl')
  tooltip.show = false
}

// Clique simples foca e abre o detalhe no drawer; clique duplo na aula navega
// direto. O cytoscape nao tem evento de duplo-clique nativo, entao detectamos
// dois toques no mesmo no dentro da janela abaixo.
const DOUBLE_TAP_MS = 350
let lastTap = { id: '', time: 0 }

function onTapNode(evt: cytoscape.EventObject): void {
  const node = evt.target
  const kind = String(node.data('kind'))
  const hashid = String(node.data('hashid'))
  const id = String(node.data('id'))
  const now = Date.now()
  const isDouble = id === lastTap.id && now - lastTap.time < DOUBLE_TAP_MS
  lastTap = { id, time: now }

  if (kind === 'note' && hashid) {
    emit('select-note', hashid)
    return
  }
  if (kind !== 'lesson' || !hashid) return
  if (isDouble) {
    navigateTo(`/aulas/${hashid}`)
    return
  }
  emit('select-lesson', {
    hashid,
    label: String(node.data('label')),
    stage: (String(node.data('stage')) || 'not_started') as LessonStage
  })
}

function bindEvents(core: cytoscape.Core): void {
  core.on('tap', 'node', onTapNode)
  core.on('mouseover', 'node', onNodeOver)
  core.on('mouseout', 'node', clearHighlight)
  core.on('dragfree', 'node', savePositions)
  core.on('layoutstop', savePositions)
  core.on('pan zoom', () => {
    tooltip.show = false
  })
}

async function buildGraph(): Promise<void> {
  if (!import.meta.client || !host.value) return
  const [{ default: cytoscapeLib }, { default: fcose }] = await Promise.all([
    import('cytoscape'),
    import('cytoscape-fcose')
  ])
  if (!fcoseRegistered) {
    cytoscapeLib.use(fcose)
    fcoseRegistered = true
  }
  const positions = loadPositions()
  const colors = resolveColors()
  cy = cytoscapeLib({
    container: host.value,
    elements: toElements(props.graph, positions, colors),
    style: buildStylesheet(colors),
    layout: layoutOptions(positions.size > 0, allPositioned(props.graph, positions)),
    minZoom: 0.08, maxZoom: 3, wheelSensitivity: 3
  })
  bindEvents(cy)
  ready.value = true
}

function rebuild(): void {
  if (!cy) return
  clearHighlight()
  const positions = loadPositions()
  cy.elements().remove()
  cy.add(toElements(props.graph, positions, resolveColors()))
  cy.layout(layoutOptions(positions.size > 0, allPositioned(props.graph, positions))).run()
}

// Reorganizar: descarta o arranjo salvo e roda o force-directed do zero.
function relayout(): void {
  if (!cy) return
  if (import.meta.client) {
    try {
      window.localStorage.removeItem(POSITIONS_KEY)
    } catch {
      // Sem storage: segue reorganizando so na sessao atual.
    }
  }
  clearHighlight()
  cy.layout(layoutOptions(false, false)).run()
}

function fit(): void {
  cy?.animate({ fit: { eles: cy.elements(), padding: 36 }, duration: 300 })
}

function zoomBy(factor: number): void {
  if (!cy) return
  const rect = host.value?.getBoundingClientRect()
  const center = { x: (rect?.width ?? 0) / 2, y: (rect?.height ?? 0) / 2 }
  cy.animate({ zoom: { level: cy.zoom() * factor, renderedPosition: center }, duration: 160 })
}

function onResize(): void {
  cy?.resize()
}

function markNotReady() {
  ready.value = false
}

onMounted(() => {
  buildGraph().catch(markNotReady)
  if (import.meta.client) window.addEventListener('resize', onResize)
})

onBeforeUnmount(() => {
  if (import.meta.client) window.removeEventListener('resize', onResize)
  cy?.destroy()
  cy = null
})

watch(() => `${props.graph.nodes.length}:${props.graph.edges.length}`, () => {
  if (cy) rebuild()
})
</script>

<template>
  <div class="ef-graph-wrap relative h-full w-full">
    <div
      ref="host"
      class="h-full w-full"
    />

    <!-- Tooltip do hover: titulo completo do no -->
    <div
      v-show="tooltip.show"
      class="pointer-events-none absolute z-20 -translate-x-1/2 -translate-y-full rounded-md border border-ef-primary bg-ef-container px-2.5 py-1.5 shadow-lg"
      :style="{ left: `${tooltip.x}px`, top: `${tooltip.y}px` }"
    >
      <p class="max-w-[220px] truncate text-xs font-medium text-ef-primary">
        {{ tooltip.text }}
      </p>
      <p
        v-if="tooltip.meta"
        class="text-[10px] uppercase tracking-wide text-ef-hint"
      >
        {{ tooltip.meta }}
      </p>
    </div>

    <!-- Controles de zoom e enquadramento -->
    <div
      v-show="ready"
      class="absolute bottom-3 right-3 flex flex-col gap-1"
    >
      <button
        type="button"
        class="flex h-8 w-8 items-center justify-center rounded-lg border border-ef-primary bg-ef-container text-ef-subdued transition-colors hover:text-ef-secondary"
        aria-label="Aproximar"
        @click="zoomBy(1.4)"
      >
        <UIcon
          name="i-lucide-plus"
          class="h-4 w-4"
        />
      </button>
      <button
        type="button"
        class="flex h-8 w-8 items-center justify-center rounded-lg border border-ef-primary bg-ef-container text-ef-subdued transition-colors hover:text-ef-secondary"
        aria-label="Afastar"
        @click="zoomBy(0.72)"
      >
        <UIcon
          name="i-lucide-minus"
          class="h-4 w-4"
        />
      </button>
      <button
        type="button"
        class="flex h-8 w-8 items-center justify-center rounded-lg border border-ef-primary bg-ef-container text-ef-subdued transition-colors hover:text-ef-secondary"
        aria-label="Ajustar à tela"
        @click="fit"
      >
        <UIcon
          name="i-lucide-maximize"
          class="h-4 w-4"
        />
      </button>
      <button
        type="button"
        class="flex h-8 w-8 items-center justify-center rounded-lg border border-ef-primary bg-ef-container text-ef-subdued transition-colors hover:text-ef-secondary"
        aria-label="Reorganizar o mapa"
        title="Reorganizar o mapa"
        @click="relayout"
      >
        <UIcon
          name="i-lucide-shuffle"
          class="h-4 w-4"
        />
      </button>
    </div>

    <!-- Legenda -->
    <div class="pointer-events-none absolute bottom-3 left-3 flex flex-col gap-1 rounded-lg border border-ef-primary bg-ef-container/80 px-3 py-2 backdrop-blur">
      <p class="mb-0.5 text-[9px] font-bold uppercase tracking-widest text-ef-hint">
        Cor = trilha · anel = progresso
      </p>
      <div class="flex flex-wrap items-center gap-x-3 gap-y-1">
        <span
          v-for="item in stageLegend"
          :key="item.label"
          class="flex items-center gap-1.5 text-[10px] text-ef-subdued"
        >
          <span
            class="h-2.5 w-2.5 rounded-full"
            :style="{ borderStyle: 'solid', borderWidth: item.width, borderColor: item.color }"
          />
          {{ item.label }}
        </span>
      </div>
    </div>
  </div>
</template>

<style scoped>
.ef-graph-wrap {
  background-color: var(--ef-graph-canvas);
}
</style>
