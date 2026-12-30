import { computed } from 'vue'
import type { Backlink } from '~/types/note'
import { usePayloadCache } from '~/composables/usePayloadCache'

export type BacklinkTarget = 'note' | 'lesson'

// Carrega os backlinks de uma nota ou de uma aula: as notas-fonte que apontam
// (via [[...]]) para o alvo. Reage a troca de hashid via watch e reusa o cache
// entre navegacoes (getCachedData); o clearNuxtData (useAuth) isola por conta.
export function useBacklinks(target: BacklinkTarget, getHashid: () => string) {
  const { $api } = useApi()
  const getCachedData = usePayloadCache()

  const hashid = computed(getHashid)
  const base = target === 'note' ? 'notes' : 'lessons'

  const { data: backlinks, pending, refresh } = useAsyncData<Backlink[]>(
    `backlinks:${target}:${hashid.value}`,
    () => $api<Backlink[]>(`/v1/${base}/${hashid.value}/backlinks`),
    { default: () => [], server: false, watch: [hashid], getCachedData }
  )

  return { backlinks, pending, refresh }
}
