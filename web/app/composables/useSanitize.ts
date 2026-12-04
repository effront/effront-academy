import DOMPurify from 'dompurify'

export function useSanitize() {
  function sanitize(html: string): string {
    if (!import.meta.client) return html
    return DOMPurify.sanitize(html, {
      ADD_TAGS: ['iframe'],
      ADD_ATTR: ['target', 'rel', 'allow', 'allowfullscreen', 'frameborder'],
      FORBID_TAGS: ['style'],
      FORBID_ATTR: ['onerror', 'onload', 'onclick', 'onmouseover'],
    })
  }

  return { sanitize }
}
