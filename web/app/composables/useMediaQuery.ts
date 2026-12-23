import { onBeforeUnmount, onMounted, ref } from 'vue'

// Reatividade sobre uma media query. Usado pelo WebLab para cair no fallback
// empilhado (sem janelas arrastaveis) em telas estreitas ou toque. Guarda
// matchMedia ausente (SSR) devolvendo false ate montar no cliente.
export function useMediaQuery(query: string) {
  const matches = ref(false)
  let mql: MediaQueryList | null = null

  function update(event: MediaQueryList | MediaQueryListEvent): void {
    matches.value = event.matches
  }

  onMounted(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return
    mql = window.matchMedia(query)
    matches.value = mql.matches
    mql.addEventListener('change', update)
  })

  onBeforeUnmount(() => {
    if (mql) mql.removeEventListener('change', update)
  })

  return matches
}
