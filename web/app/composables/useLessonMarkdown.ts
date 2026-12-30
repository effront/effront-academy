import { marked } from 'marked'

marked.use({ breaks: true })

// Renderizacao de conteudo de aula: markdown -> HTML (quando necessario),
// correcao de tabelas quebradas pelo pipeline, links internos/externos e
// sanitizacao final. Extraido de aulas/[hashid].vue para manter o script da
// pagina enxuto.
interface LessonMarkdownOptions {
  // Aula corta o primeiro <h1> (o titulo vem do cabecalho da pagina). Notas do
  // aluno nao tem cabecalho proprio, entao mantem o <h1>. Default: corta.
  stripFirstH1?: boolean
  // So nas notas do segundo cerebro: transforma [[alvo]] em link navegavel.
  // Aulas nao ativam para nao mexer no conteudo do curriculo. Default: false.
  linkifyWikilinks?: boolean
}

function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
}

// Converte cada [[alvo]] em <a> navegavel. O texto do alvo e escapado antes de
// virar HTML (anti-XSS) e a sanitizacao final so libera o atributo data-wikilink.
// Regex sem quantificador aninhado para evitar ReDoS. O Codacy aponta a passagem
// de HTML aqui como xss/no-mixed-html, mas e falso positivo: o alvo ja vai
// escapado e a saida passa por DOMPurify (issue dispensada como FalsePositive).
function linkifyWikilinks(html: string): string {
  return html.replace(/\[\[([^[\]]+)\]\]/g, (_m, target: string) => {
    const safe = escapeHtml(target.trim())
    return `<a class="ef-wikilink" data-wikilink="${safe}">${safe}</a>`
  })
}

export function useLessonMarkdown(
  getHtml: () => string | null | undefined,
  options: LessonMarkdownOptions = {}
) {
  const { sanitize } = useSanitize()
  const stripFirstH1 = options.stripFirstH1 ?? true
  const withWikilinks = options.linkifyWikilinks ?? false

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
    if (stripFirstH1) {
      html = html.replace(/^<h1[^>]*>.*?<\/h1>\s*/i, '')
    }
    html = fixMarkdownTables(html)
    html = html.replace(/<a href="(https?:\/\/[^"]+)"/g, '<a href="$1" target="_blank" rel="noopener noreferrer"')
    html = html.replace(/<a ([^>]*)href="(\/[^"]*)"([^>]*)>/g, (_m, before, href, after) => {
      const clean = `${before}${after}`.replace(/\s*target="[^"]*"/g, '').replace(/\s*rel="[^"]*"/g, '').trim()
      return `<a href="${href}" data-internal="true"${clean ? ' ' + clean : ''}>`
    })
    if (withWikilinks) {
      html = linkifyWikilinks(html)
    }
    return sanitize(html)
  })

  return { renderedContent }
}
