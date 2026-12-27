import { onMounted, ref, watch } from 'vue'

export interface LessonSection {
  id: string
  title: string
  html: string
}

// Quebra o HTML ja renderizado de uma aula em secoes colapsaveis, uma por
// titulo de nivel 2 (##), no estilo das "Task" do TryHackMe. O conteudo antes
// do primeiro ## vira o "lead" (sempre visivel no topo). Roda so no cliente,
// porque usa o DOM para separar sem reparsear markdown. O HTML ja vem
// sanitizado de useLessonMarkdown, entao e seguro reinseri-lo via v-html.
export function useLessonSections(getHtml: () => string | null | undefined) {
  const lead = ref<string>('')
  const sections = ref<LessonSection[]>([])

  function rebuild() {
    const html = getHtml()
    if (!html) {
      lead.value = ''
      sections.value = []
      return
    }
    // No servidor nao ha DOM: devolve tudo como lead (o bloco fica em
    // ClientOnly, entao isso so cobre a ausencia de document).
    if (typeof document === 'undefined') {
      lead.value = html
      sections.value = []
      return
    }

    const container = document.createElement('div')
    container.innerHTML = html

    let leadHtml = ''
    const built: LessonSection[] = []
    let current: { title: string, parts: string[] } | null = null
    let index = 0

    const flush = () => {
      if (current) {
        built.push({ id: `sec-${index}`, title: current.title, html: current.parts.join('') })
        index += 1
        current = null
      }
    }

    Array.from(container.childNodes).forEach((node) => {
      const el = node.nodeType === Node.ELEMENT_NODE ? (node as HTMLElement) : null
      if (el && el.tagName === 'H2') {
        flush()
        const title = el.textContent?.trim()
        current = { title: title && title.length > 0 ? title : `Seção ${index + 1}`, parts: [] }
        return
      }
      const chunk = el ? el.outerHTML : (node.textContent ?? '')
      if (current) {
        current.parts.push(chunk)
      } else {
        leadHtml += chunk
      }
    })
    flush()

    lead.value = leadHtml.trim()
    sections.value = built
  }

  watch(() => getHtml(), rebuild, { immediate: true })
  onMounted(rebuild)

  return { lead, sections }
}
