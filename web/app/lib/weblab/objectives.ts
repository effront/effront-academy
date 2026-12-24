import type { TranscriptEntry, WebLabObjective } from './types'

// Avaliacao declarativa dos objetivos do WebLab contra o historico do
// proxy/navegador. Puro e deterministico: um objetivo esta concluido quando
// existe no historico uma requisicao que bate com TODOS os campos presentes no
// assert (method, path, status, body_includes). Campos ausentes no assert sao
// ignorados, entao um assert so com path ja basta para marcar.
export function objectiveMet(objective: WebLabObjective, history: readonly TranscriptEntry[]): boolean {
  const assert = objective.assert
  return history.some((entry) => {
    if (assert.method && entry.method.toUpperCase() !== assert.method.toUpperCase()) return false
    if (assert.path && entry.path !== assert.path) return false
    if (typeof assert.status === 'number' && entry.status !== assert.status) return false
    if (assert.body_includes && !entry.response_body.includes(assert.body_includes)) return false
    return true
  })
}

// Conjunto de ids de objetivos ja concluidos, dado o historico atual.
export function completedObjectiveIds(
  objectives: readonly WebLabObjective[],
  history: readonly TranscriptEntry[]
): Set<string> {
  const done = new Set<string>()
  for (const objective of objectives) {
    if (objectiveMet(objective, history)) done.add(objective.id)
  }
  return done
}
