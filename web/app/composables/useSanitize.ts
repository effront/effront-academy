import DOMPurify from 'dompurify'

const PURIFY_OPTIONS = {
  ADD_ATTR: ['target', 'rel'],
  FORBID_TAGS: ['style', 'iframe'],
  FORBID_ATTR: ['onerror', 'onload', 'onclick', 'onmouseover']
}

export function useSanitize() {
  function sanitize(html: string): string {
    if (!import.meta.client) return html
    return DOMPurify.sanitize(html, PURIFY_OPTIONS) // nosemgrep: javascript.browser.security.insecure-document-method.insecure-document-method
  }

  return { sanitize }
}
