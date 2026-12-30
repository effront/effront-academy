import { useNuxtApp } from '#app'

// Causas em que o useAsyncData deve REFAZER o fetch em vez de reusar o cache: troca
// de dependencia observada (watch) e refresh explicito (manual ou hook). Na montagem
// inicial (navegacao/revisita de pagina) o cache e reusado, preservando o ganho de
// performance (fim dos 2-3s ao revisitar). Sem isso, um painel com periodo/filtro
// observado nunca recarrega, porque o cache da key fixa curto-circuita o watch.
const REFETCH_CAUSES = new Set(['watch', 'refresh:manual', 'refresh:hook'])

interface CacheContext {
  cause?: string
}

// Helper de getCachedData para useAsyncData. O clearNuxtData() no login/logout
// (useAuth) garante o isolamento por conta, entao cachear aqui e seguro.
export function usePayloadCache() {
  const nuxtApp = useNuxtApp()
  return (key: string, _nuxtApp?: unknown, context?: CacheContext) => {
    if (context?.cause && REFETCH_CAUSES.has(context.cause)) {
      return undefined
    }
    return Reflect.get(nuxtApp.payload.data, key) ?? Reflect.get(nuxtApp.static.data, key)
  }
}
