import type { HighlighterGeneric } from 'shiki'

let highlighterPromise: Promise<HighlighterGeneric<never, never>> | null = null

const LANGS = [
  'bash', 'shell', 'python', 'javascript', 'typescript', 'ruby', 'sql',
  'json', 'yaml', 'html', 'css', 'http', 'powershell', 'dockerfile',
  'xml', 'php', 'c', 'go', 'java', 'plaintext'
]

function getHighlighter() {
  if (!highlighterPromise) {
    highlighterPromise = import('shiki').then(({ createHighlighter }) =>
      createHighlighter({
        themes: ['vitesse-dark'],
        langs: LANGS
      })
    )
  }
  return highlighterPromise
}

export function useHighlight() {
  async function highlightCode(code: string, lang: string): Promise<string> {
    const hi = await getHighlighter()
    const resolved = LANGS.includes(lang) ? lang : 'plaintext'
    return hi.codeToHtml(code, {
      lang: resolved,
      theme: 'vitesse-dark',
      transformers: [{
        pre(node) {
          node.properties.style = ''
        }
      }]
    })
  }

  async function highlightAllBlocks(container: HTMLElement) {
    const blocks = container.querySelectorAll('pre > code')
    if (!blocks.length) return

    const hi = await getHighlighter()

    for (const codeEl of blocks) {
      const pre = codeEl.parentElement
      if (!pre || pre.dataset.highlighted) continue

      const classAttr = codeEl.className || ''
      const langMatch = classAttr.match(/(?:language-|lang-)(\w+)/)
      const lang = langMatch?.[1] || 'plaintext'
      const resolved = LANGS.includes(lang) ? lang : 'plaintext'
      const code = codeEl.textContent || ''

      const html = hi.codeToHtml(code, {
        lang: resolved,
        theme: 'vitesse-dark',
        transformers: [{
          pre(node) {
            node.properties.style = ''
          }
        }]
      })

      const wrapper = document.createElement('div')
      wrapper.classList.add('code-block-wrapper')
      wrapper.innerHTML = html // nosemgrep: javascript.browser.security.insecure-document-method.insecure-document-method // eslint-disable-line vue/no-v-html -- trusted shiki output

      const copyBtn = document.createElement('button')
      copyBtn.className = 'code-copy-btn'
      copyBtn.textContent = 'Copiar'
      copyBtn.addEventListener('click', () => {
        navigator.clipboard.writeText(code).then(() => {
          copyBtn.textContent = 'Copiado!'
          setTimeout(() => {
            copyBtn.textContent = 'Copiar'
          }, 1500)
        }).catch(() => { /* clipboard access denied */ })
      })

      if (lang !== 'plaintext') {
        const langLabel = document.createElement('span')
        langLabel.className = 'code-lang-label'
        langLabel.textContent = lang
        wrapper.prepend(langLabel)
      }

      wrapper.prepend(copyBtn)
      pre.replaceWith(wrapper)
    }
  }

  return { highlightCode, highlightAllBlocks }
}
