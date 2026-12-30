<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useNotes } from '~/composables/useNotes'

const props = withDefaults(defineProps<{
  source: string
  buttonLabel?: string
}>(), { buttonLabel: 'Destilar em nota' })

const emit = defineEmits<{ reference: [wikilink: string] }>()

const { create } = useNotes()

const open = ref(false)
const title = ref('')
const body = ref('')
const tagsInput = ref('')
const saving = ref(false)
const failed = ref(false)

// Prefill do corpo com o trecho de origem ao abrir; o usuario refina o que vira
// nota permanente (sem exigir selecao sofisticada no editor).
watch(open, (value) => {
  if (!value) return
  body.value = props.source.trim()
  title.value = ''
  tagsInput.value = ''
  failed.value = false
})

function parseTags(): string[] {
  return tagsInput.value.split(',').map(tag => tag.trim()).filter(tag => tag.length > 0)
}

// Titulo obrigatorio: a referencia [[Titulo]] so materializa o backlink quando
// bate com o titulo da nota, entao um recorte do corpo nao serve de alvo.
const canSubmit = computed(() => Boolean(title.value.trim() && body.value.trim()))

function submit() {
  const cleanTitle = title.value.trim()
  if (!cleanTitle || !body.value.trim()) return
  saving.value = true
  failed.value = false
  create({ kind: 'permanent', body_raw: body.value, title: cleanTitle, tags: parseTags() })
    .then(() => {
      emit('reference', `[[${cleanTitle}]]`)
      open.value = false
      saving.value = false
    })
    .catch(() => {
      failed.value = true
      saving.value = false
    })
}
</script>

<template>
  <div class="inline-flex">
    <button
      type="button"
      class="flex items-center gap-1.5 rounded-md border border-ef-primary px-2 py-1 text-[10px] font-medium text-ef-hint transition-colors hover:text-ef-secondary"
      @click="open = true"
    >
      <UIcon
        name="i-lucide-sparkles"
        class="h-3.5 w-3.5"
      />
      {{ buttonLabel }}
    </button>

    <Teleport to="body">
      <div
        v-if="open"
        class="fixed inset-0 z-50 flex items-center justify-center bg-ef-overlay px-4"
        @click.self="open = false"
      >
        <div class="w-full max-w-lg rounded-xl border border-ef-emphasis bg-ef-surface p-5 shadow-ef-sm">
          <div class="mb-4 flex items-center gap-2">
            <UIcon
              name="i-lucide-sparkles"
              class="h-4 w-4 text-emerald-400"
            />
            <h2 class="text-sm font-semibold text-ef-primary">
              Promover para nota permanente
            </h2>
          </div>

          <form
            class="flex flex-col gap-3"
            @submit.prevent="submit"
          >
            <div>
              <label class="mb-1 block text-[10px] font-bold uppercase tracking-wider text-ef-hint">Título</label>
              <UInput
                v-model="title"
                placeholder="Um nome curto para a nota"
                size="sm"
                class="w-full"
              />
              <p
                v-if="!title.trim()"
                class="mt-1 text-[10px] text-ef-hint"
              >
                O título é obrigatório, ele vira o alvo da referência [[...]].
              </p>
            </div>
            <div>
              <label class="mb-1 block text-[10px] font-bold uppercase tracking-wider text-ef-hint">Conteúdo</label>
              <textarea
                v-model="body"
                rows="6"
                placeholder="O trecho que vira conhecimento permanente..."
                class="w-full resize-y rounded-md border border-ef-primary bg-ef-container px-3 py-2 font-mono text-xs leading-relaxed text-ef-secondary placeholder:text-ef-hint focus:border-ef-emphasis focus:outline-none"
              />
            </div>
            <div>
              <label class="mb-1 block text-[10px] font-bold uppercase tracking-wider text-ef-hint">Tags (separadas por vírgula)</label>
              <UInput
                v-model="tagsInput"
                placeholder="recon, web, metodologia"
                size="sm"
                class="w-full"
              />
            </div>

            <p
              v-if="failed"
              class="text-xs text-red-400/80"
            >
              Não foi possível criar a nota. Tente novamente.
            </p>

            <div class="flex items-center justify-between pt-1">
              <p class="text-[10px] text-ef-hint">
                Uma referência [[...]] volta para a origem.
              </p>
              <div class="flex gap-2">
                <UButton
                  label="Cancelar"
                  color="neutral"
                  variant="ghost"
                  size="sm"
                  @click="open = false"
                />
                <UButton
                  type="submit"
                  label="Criar nota"
                  color="neutral"
                  variant="outline"
                  size="sm"
                  :loading="saving"
                  :disabled="!canSubmit"
                />
              </div>
            </div>
          </form>
        </div>
      </div>
    </Teleport>
  </div>
</template>
