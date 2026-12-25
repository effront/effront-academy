import { marked } from 'marked'

marked.use({ breaks: true })

// Renderizacao de conteudo de aula: markdown -> HTML (quando necessario),
// correcao de tabelas quebradas pelo pipeline, links internos/externos e
// sanitizacao final. Extraido de aulas/[hashid].vue para manter o script da
// pagina enxuto.
export function useLessonMarkdown(getHtml: () => string | null | undefined) {
  const { sanitize } = useSanitize()

  function fixMarkdownTables(html: string): string {
    const lines = html.split('\n')
    const result: string[] = []
    let i = 0

    while (i < lines.length) {
      const line = lines[i] ?? ''
      const stripped = line.replace(/<\/?p>/g, '').trim()
      if (stripped.startsWith('|') && stripped.endsWith('|')) {
        const tableLines: string[] = []
        while (i < lines.length) {
          const raw = (lines[i] ?? '').replace(/<\/?p>/g, '').trim()
          if (!raw.startsWith('|')) break
          tableLines.push(raw)
          i++
        }
        if (tableLines.length >= 2) {
          result.push(marked.parse(tableLines.join('\n')) as string)
        } else {
          result.push(...tableLines.map(l => `<p>${l}</p>`))
        }
      } else {
        result.push(line)
        i++
      }
    }
    return result.join('\n')
  }

  const renderedContent = computed(() => {
    const raw = getHtml()
    if (!raw) return null
    let html = raw.trim().startsWith('<') ? raw : (marked.parse(raw) as string)
    html = html.replace(/^<h1[^>]*>.*?<\/h1>\s*/i, '')
    html = fixMarkdownTables(html)
    html = html.replace(/<a href="(https?:\/\/[^"]+)"/g, '<a href="$1" target="_blank" rel="noopener noreferrer"')
    html = html.replace(/<a ([^>]*)href="(\/[^"]*)"([^>]*)>/g, (_m, before, href, after) => {
      const clean = `${before}${after}`.replace(/\s*target="[^"]*"/g, '').replace(/\s*rel="[^"]*"/g, '').trim()
      return `<a href="${href}" data-internal="true"${clean ? ' ' + clean : ''}>`
    })
    return sanitize(html)
  })

  return { renderedContent }
}
