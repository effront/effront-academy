export function useNotepad(lessonHashid: string) {
  const key = `effront-notepad-${lessonHashid}`
  const content = ref('')

  let timeout: ReturnType<typeof setTimeout>

  onMounted(() => {
    content.value = localStorage.getItem(key) || ''
  })

  watch(content, (val) => {
    clearTimeout(timeout)
    timeout = setTimeout(() => {
      localStorage.setItem(key, val)
    }, 500)
  })

  return { content }
}
