import DOMPurify from 'dompurify'

export function useSanitize() {
  function sanitize(html: string): string {
    if (!import.meta.client) {
      return html
        .replace(/<script[\s>][\s\S]*?<\/script>/gi, '')
        .replace(/\bon\w+=["'][^"']*["']/gi, '')
        .replace(/javascript:/gi, '')
    }
    return DOMPurify.sanitize(html, {
      ADD_ATTR: ['target', 'rel'],
      FORBID_TAGS: ['style', 'iframe'],
      FORBID_ATTR: ['onerror', 'onload', 'onclick', 'onmouseover']
    })
  }

  return { sanitize }
}
