import { computed } from 'vue'
import type { KnowledgeGraph } from '~/types/graph'
import { usePayloadCache } from '~/composables/usePayloadCache'

// Carrega o grafo de conhecimento do aluno: GET /v1/cerebro/graph. Client-only
// (server: false) porque o render e client-only (cytoscape) e o payload reusa o
// cache entre navegacoes (getCachedData); o clearNuxtData (useAuth) isola por conta.
export function useKnowledgeGraph() {
  const { $api } = useApi()
  const getCachedData = usePayloadCache()

  const { data: graph, pending, error, refresh } = useAsyncData<KnowledgeGraph>(
    'cerebro-graph',
    () => $api<KnowledgeGraph>('/v1/cerebro/graph'),
    { default: () => ({ nodes: [], edges: [] }), server: false, getCachedData }
  )

  const nodeCount = computed(() => graph.value?.nodes.length ?? 0)
  // So nos de nota: se o aluno ainda nao criou nenhuma, o hub mostra o empty state.
  const hasNotes = computed(() => (graph.value?.nodes ?? []).some(node => node.type === 'note'))

  return { graph, pending, error, refresh, nodeCount, hasNotes }
}
