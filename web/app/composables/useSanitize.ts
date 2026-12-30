import DOMPurify from 'dompurify'

const PURIFY_OPTIONS = {
  // data-wikilink: usado so no preview de notas para [[alvo]] navegavel.
  ADD_ATTR: ['target', 'rel', 'data-wikilink'],
  FORBID_TAGS: ['style', 'iframe'],
  FORBID_ATTR: ['onerror', 'onload', 'onclick', 'onmouseover']
}

export function useSanitize() {
  function sanitize(html: string): string {
    if (!import.meta.client) return html
    return DOMPurify.sanitize(html, PURIFY_OPTIONS)
  }

  return { sanitize }
}
