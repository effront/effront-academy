import { useApi } from '~/composables/useApi'

// Resolucao de [[alvo]] clicado no preview de uma nota. O backend responde com o
// tipo do alvo (nota ou aula) ou o literal null quando nao encontra.
interface ResolvedNote {
  type: 'note'
  hashid: string
}
interface ResolvedLesson {
  type: 'lesson'
  hashid: string
  slug: string
}
type ResolveResult = ResolvedNote | ResolvedLesson | null

// Handler de clique delegado para o container do preview: se o alvo (ou um
// ancestral) for um .ef-wikilink, resolve o destino e navega. Aula vai para a
// rota da aula; nota abre o detalhe no hub /cerebro; alvo nao resolvido avisa
// de forma discreta.
export function useWikilinkNav() {
  const { $api } = useApi()
  const toast = useToast()

  function resolveAndGo(target: string): Promise<void> {
    return $api<ResolveResult>(`/v1/notes/resolve?target=${encodeURIComponent(target)}`)
      .then((result) => {
        if (!result) {
          toast.add({ title: `Nenhuma nota ou aula chamada "${target}"`, color: 'neutral' })
          return
        }
        if (result.type === 'lesson') {
          void navigateTo(`/aulas/${result.hashid}`)
          return
        }
        void navigateTo(`/cerebro?note=${result.hashid}`)
      })
      .catch(() => {
        toast.add({ title: 'Não foi possível abrir o link agora', color: 'neutral' })
      })
  }

  function onWikilinkClick(event: MouseEvent): void {
    const node = event.target
    const link = node instanceof HTMLElement ? node.closest('.ef-wikilink') : null
    if (!link) return
    event.preventDefault()
    const target = link.getAttribute('data-wikilink')
    if (!target) return
    resolveAndGo(target).catch(() => { /* resolveAndGo ja trata erros */ })
  }

  return { onWikilinkClick }
}
