export function useChecklist(lessonHashid: string, items: string[]) {
  const key = `effront-checklist-${lessonHashid}`
  const checked = ref<Set<number>>(new Set())

  onMounted(() => {
    try {
      const stored = localStorage.getItem(key)
      if (stored) checked.value = new Set(JSON.parse(stored))
    } catch { /* localStorage may be unavailable */ }
  })

  function toggle(index: number) {
    const next = new Set(checked.value)
    if (next.has(index)) next.delete(index)
    else next.add(index)
    checked.value = next
    localStorage.setItem(key, JSON.stringify([...next]))
  }

  const progress = computed(() => items.length ? Math.round((checked.value.size / items.length) * 100) : 0)

  return { checked, toggle, progress }
}
