// Contrato do grafo de conhecimento do "segundo cerebro".
// Fonte da verdade: api (Learning::KnowledgeGraph + CerebroController#graph).
// Mudou o payload do GET /v1/cerebro/graph? Atualize aqui.

import type { NoteKind } from '~/types/note'

// Estagio de dominio da aula, usado para colorir o no.
export type LessonStage = 'not_started' | 'in_progress' | 'completed' | 'mastered'

// Tipo do no: estrutura do curriculo (module/lesson) ou nota do aluno (note).
export type GraphNodeType = 'module' | 'lesson' | 'note'

// Tipo da aresta: arestas de conteudo (do curriculo) + wikilink (do aluno).
export type GraphEdgeType = 'module_lesson' | 'prerequisite' | 'path_sequence' | 'wikilink'

// O `id` carrega o UUID interno (ex.: "lesson-<uuid>"); para NAVEGAR use hashid/slug.
export interface GraphNode {
  id: string
  type: GraphNodeType
  label: string
  // Presentes em aulas (type = 'lesson'):
  hashid?: string
  slug?: string
  stage?: LessonStage
  // Presente em notas (type = 'note'): hashid tambem vem preenchido.
  kind?: NoteKind
}

export interface GraphEdge {
  from: string
  to: string
  type: GraphEdgeType
}

export interface KnowledgeGraph {
  nodes: GraphNode[]
  edges: GraphEdge[]
}

// Dados minimos de uma aula selecionada no grafo, passados ao detalhe no drawer.
export interface GraphLessonSelection {
  hashid: string
  label: string
  stage: LessonStage
}
