import DOMPurify from 'dompurify'

export function useSanitize() {
  function sanitize(html: string): string {
    if (!import.meta.client) {
      return html
        .replace(/<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script\s*>/gi, '')
        .replace(/\bon\w+\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>]*)/gi, '')
        .replace(/href\s*=\s*["']?\s*javascript\s*:/gi, 'href="')
    }
    return DOMPurify.sanitize(html, {
      ADD_ATTR: ['target', 'rel'],
      FORBID_TAGS: ['style', 'iframe'],
      FORBID_ATTR: ['onerror', 'onload', 'onclick', 'onmouseover']
    })
  }

  return { sanitize }
}
