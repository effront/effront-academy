<script setup lang="ts">
const props = defineProps<{
  lessonHashid: string
  labType?: string | null
  frontMatter?: Record<string, unknown> | null
  hasLab?: boolean
}>()

const { isLoggedIn } = useAuth()

const checklist = computed<string[]>(() => {
  const items = props.frontMatter?.checklist
  return Array.isArray(items) ? items : []
})

const hints = computed<string[]>(() => {
  const items = props.frontMatter?.hints
  return Array.isArray(items) ? items : []
})

const resources = computed<Array<{ title: string, url: string }>>(() => {
  const items = props.frontMatter?.resources
  return Array.isArray(items) ? items : []
})

interface Tab {
  key: string
  icon: string
  label: string
  show: boolean
}

const tabs = computed<Tab[]>(() => [
  { key: 'lab', icon: 'i-lucide-server', label: 'Lab', show: !!props.hasLab && isLoggedIn.value },
  { key: 'notepad', icon: 'i-lucide-pencil', label: 'Notas', show: isLoggedIn.value },
  { key: 'checklist', icon: 'i-lucide-list-checks', label: 'Checklist', show: checklist.value.length > 0 },
  { key: 'hints', icon: 'i-lucide-lightbulb', label: 'Dicas', show: hints.value.length > 0 },
  { key: 'links', icon: 'i-lucide-link', label: 'Links', show: resources.value.length > 0 }
].filter(t => t.show))

const activeTab = ref('')

watchEffect(() => {
  const available = tabs.value
  if (available.length && !available.find(t => t.key === activeTab.value)) {
    activeTab.value = available[0]!.key
  }
})

const { content: noteContent } = useNotepad(props.lessonHashid)
const { checked, toggle, progress } = useChecklist(props.lessonHashid, checklist.value)

const revealedHints = ref(0)

onMounted(() => {
  try {
    const stored = localStorage.getItem(`effront-hints-${props.lessonHashid}`)
    if (stored) revealedHints.value = parseInt(stored) || 0
  } catch { /* localStorage may be unavailable */ }
})

function revealNextHint() {
  if (revealedHints.value < hints.value.length) {
    revealedHints.value++
    localStorage.setItem(`effront-hints-${props.lessonHashid}`, String(revealedHints.value))
  }
}
</script>

<template>
  <div class="rounded-xl border border-white/[0.08] bg-white/[0.02] overflow-hidden">
    <!-- Tab bar -->
    <div class="flex items-center gap-0.5 p-1.5 border-b border-white/[0.06]">
      <button
        v-for="tab in tabs"
        :key="tab.key"
        class="flex items-center justify-center w-8 h-8 rounded-lg transition-all"
        :class="activeTab === tab.key
          ? 'bg-white/[0.08] text-white'
          : 'text-white/25 hover:text-white/50 hover:bg-white/[0.04]'"
        :title="tab.label"
        @click="activeTab = tab.key"
      >
        <UIcon
          :name="tab.icon"
          class="w-4 h-4"
        />
      </button>
    </div>

    <!-- Tab content -->
    <div class="p-4 max-h-[calc(100vh-10rem)] overflow-y-auto">
      <!-- Lab tab -->
      <div
        v-if="activeTab === 'lab'"
        class="resource-lab-controls"
      >
        <LabControls
          :lesson-hashid="lessonHashid"
          :lab-type="labType || undefined"
        />
      </div>

      <!-- Notepad tab -->
      <div v-else-if="activeTab === 'notepad'">
        <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
          Anotacoes
        </p>
        <textarea
          v-model="noteContent"
          placeholder="Suas anotacoes desta aula..."
          class="w-full h-64 bg-white/[0.03] border border-white/[0.08] rounded-lg p-3 text-xs text-white/70 placeholder-white/20 resize-none focus:outline-none focus:border-white/[0.15] transition-colors font-mono"
        />
        <p class="text-[10px] text-white/15 mt-1.5">
          Salvo automaticamente
        </p>
      </div>

      <!-- Checklist tab -->
      <div v-else-if="activeTab === 'checklist'">
        <div class="flex items-center justify-between mb-3">
          <p class="text-[10px] font-bold tracking-widest uppercase text-white/25">
            Checklist
          </p>
          <span class="text-[10px] font-mono text-white/25 tabular-nums">{{ progress }}%</span>
        </div>
        <div
          v-if="progress > 0"
          class="w-full bg-white/[0.06] rounded-full h-1 mb-3"
        >
          <div
            class="bg-emerald-500 h-1 rounded-full transition-all"
            :style="{ width: `${progress}%` }"
          />
        </div>
        <div class="space-y-1">
          <button
            v-for="(item, i) in checklist"
            :key="i"
            class="flex items-start gap-2.5 w-full text-left px-2 py-2 rounded-md hover:bg-white/[0.03] transition-colors"
            @click="toggle(i)"
          >
            <div
              class="w-4 h-4 mt-0.5 rounded border shrink-0 flex items-center justify-center transition-colors"
              :class="checked.has(i)
                ? 'border-emerald-500 bg-emerald-500/20'
                : 'border-white/[0.15]'"
            >
              <UIcon
                v-if="checked.has(i)"
                name="i-lucide-check"
                class="w-2.5 h-2.5 text-emerald-400"
              />
            </div>
            <span
              class="text-xs leading-relaxed transition-colors"
              :class="checked.has(i) ? 'text-white/30 line-through' : 'text-white/60'"
            >{{ item }}</span>
          </button>
        </div>
      </div>

      <!-- Hints tab -->
      <div v-else-if="activeTab === 'hints'">
        <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
          Dicas ({{ revealedHints }}/{{ hints.length }})
        </p>
        <div class="space-y-2">
          <div
            v-for="(hint, i) in hints"
            :key="i"
            class="rounded-lg p-3 text-xs"
            :class="i < revealedHints
              ? 'bg-white/[0.03] border border-white/[0.08] text-white/60'
              : 'bg-white/[0.02] border border-dashed border-white/[0.06]'"
          >
            <template v-if="i < revealedHints">
              {{ hint }}
            </template>
            <span
              v-else
              class="text-white/15 italic"
            >Dica {{ i + 1 }} oculta</span>
          </div>
        </div>
        <button
          v-if="revealedHints < hints.length"
          class="flex items-center justify-center gap-2 w-full mt-3 px-3 py-2 rounded-lg bg-white/[0.04] border border-white/[0.08] text-xs font-bold text-white/40 hover:text-white/70 hover:border-white/[0.14] transition-all"
          @click="revealNextHint"
        >
          <UIcon
            name="i-lucide-eye"
            class="w-3.5 h-3.5"
          />
          Revelar dica
        </button>
      </div>

      <!-- Links tab -->
      <div v-else-if="activeTab === 'links'">
        <p class="text-[10px] font-bold tracking-widest uppercase text-white/25 mb-3">
          Recursos
        </p>
        <div class="space-y-1.5">
          <a
            v-for="(res, i) in resources"
            :key="i"
            :href="res.url"
            target="_blank"
            rel="noopener noreferrer"
            class="flex items-center gap-2.5 px-3 py-2.5 rounded-lg bg-white/[0.03] border border-white/[0.06] hover:border-white/[0.12] transition-colors group"
          >
            <UIcon
              name="i-lucide-external-link"
              class="w-3.5 h-3.5 text-white/20 group-hover:text-white/50 shrink-0"
            />
            <span class="text-xs text-white/50 group-hover:text-white/80 truncate">{{ res.title }}</span>
          </a>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.resource-lab-controls :deep(> div) {
  margin-top: 0;
}
</style>
