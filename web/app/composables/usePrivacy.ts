const STORAGE_KEY = 'effront:privacy'

export function usePrivacy() {
  const privacyMode = useState('privacy:active', () => false)

  if (import.meta.client) {
    const stored = localStorage.getItem(STORAGE_KEY)
    if (stored === 'true') {
      privacyMode.value = true
      document.documentElement.classList.add('privacy-active')
    }
  }

  function togglePrivacy() {
    privacyMode.value = !privacyMode.value

    if (import.meta.client) {
      localStorage.setItem(STORAGE_KEY, privacyMode.value.toString())

      if (privacyMode.value) {
        document.documentElement.classList.add('privacy-active')
      } else {
        document.documentElement.classList.remove('privacy-active')
      }
    }
  }

  return { privacyMode, togglePrivacy }
}
