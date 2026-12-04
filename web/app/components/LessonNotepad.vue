<script setup lang="ts">
const props = defineProps<{
  lessonHashid: string
}>()

const { content } = useNotepad(props.lessonHashid)

const textarea = ref<HTMLTextAreaElement | null>(null)
const lineCount = computed(() => (content.value || '\n').split('\n').length)
const charCount = computed(() => content.value.length)
const cursorLine = ref(1)
const cursorCol = ref(1)
const collapsed = ref(false)

function updateCursor() {
  if (!textarea.value) return
  const pos = textarea.value.selectionStart
  const before = content.value.substring(0, pos)
  cursorLine.value = before.split('\n').length
  cursorCol.value = pos - before.lastIndexOf('\n')
}

function handleTab(e: KeyboardEvent) {
  if (!textarea.value) return
  e.preventDefault()
  const start = textarea.value.selectionStart
  const end = textarea.value.selectionEnd
  content.value = content.value.substring(0, start) + '  ' + content.value.substring(end)
  nextTick(() => {
    textarea.value!.selectionStart = textarea.value!.selectionEnd = start + 2
  })
}
</script>

<template>
  <div
    class="rounded-xl border border-white/[0.08] bg-[#0c0c0c] overflow-hidden flex flex-col"
    :class="collapsed ? '' : 'min-h-[280px]'"
  >
    <!-- Title bar -->
    <div class="flex items-center justify-between px-3 py-1.5 bg-[#1a1a1a] border-b border-white/[0.06] select-none">
      <div class="flex items-center gap-2">
        <UIcon
          name="i-lucide-file-text"
          class="w-3 h-3 text-white/20"
        />
        <span class="text-[11px] font-medium text-white/40">Notepad</span>
        <span class="text-[10px] text-white/15 font-mono">- anotacoes.txt</span>
      </div>
      <div class="flex items-center gap-1">
        <button
          class="w-5 h-5 rounded flex items-center justify-center text-white/20 hover:text-white/50 hover:bg-white/[0.06] transition-colors"
          :title="collapsed ? 'Expandir' : 'Minimizar'"
          @click="collapsed = !collapsed"
        >
          <UIcon
            :name="collapsed ? 'i-lucide-maximize-2' : 'i-lucide-minimize-2'"
            class="w-3 h-3"
          />
        </button>
      </div>
    </div>

    <template v-if="!collapsed">
      <!-- Editor area -->
      <div class="flex flex-1 overflow-hidden">
        <!-- Line numbers -->
        <div class="py-2 px-0 select-none border-r border-white/[0.04] bg-[#0a0a0a] min-w-[32px]">
          <div
            v-for="n in lineCount"
            :key="n"
            class="text-[11px] font-mono text-white/10 text-right pr-2 pl-1 leading-[1.65]"
            :class="n === cursorLine ? 'text-white/25' : ''"
          >
            {{ n }}
          </div>
        </div>

        <!-- Text area -->
        <textarea
          ref="textarea"
          v-model="content"
          spellcheck="false"
          placeholder="Suas anotacoes..."
          class="flex-1 bg-transparent text-[12px] text-white/65 font-mono leading-[1.65] p-2 resize-none focus:outline-none placeholder-white/10 caret-emerald-400/70"
          @keyup="updateCursor"
          @click="updateCursor"
          @keydown.tab="handleTab"
        />
      </div>

      <!-- Status bar -->
      <div class="flex items-center justify-between px-3 py-1 bg-[#111] border-t border-white/[0.04]">
        <div class="flex items-center gap-3">
          <span class="text-[10px] font-mono text-white/15 tabular-nums">Ln {{ cursorLine }}, Col {{ cursorCol }}</span>
          <span class="text-[10px] font-mono text-white/15 tabular-nums">{{ charCount }} chars</span>
        </div>
        <div class="flex items-center gap-2">
          <span class="text-[10px] font-mono text-white/10">UTF-8</span>
          <div class="flex items-center gap-1">
            <div class="w-1 h-1 rounded-full bg-emerald-500/40" />
            <span class="text-[10px] text-white/15">salvo</span>
          </div>
        </div>
      </div>
    </template>

    <!-- Collapsed preview -->
    <div
      v-else
      class="px-3 py-1.5 flex items-center justify-between"
    >
      <span class="text-[10px] text-white/15 font-mono truncate max-w-[180px]">
        {{ content ? content.split('\n')[0] : 'Vazio' }}
      </span>
      <span class="text-[10px] text-white/10 font-mono tabular-nums">{{ lineCount }} linhas</span>
    </div>
  </div>
</template>
