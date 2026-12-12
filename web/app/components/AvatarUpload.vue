<script setup lang="ts">
const props = withDefaults(defineProps<{
  currentUrl: string | null
  size?: string
}>(), {
  size: '96'
})

const emit = defineEmits<{
  upload: [file: File]
  remove: []
}>()

const toast = useToast()

const fileInput = ref<HTMLInputElement | null>(null)
const previewUrl = ref<string | null>(null)
const selectedFile = ref<File | null>(null)
const uploading = ref(false)

const MAX_SIZE = 5 * 1024 * 1024

const sizeStyle = computed(() => ({
  width: `${props.size}px`,
  height: `${props.size}px`
}))

const hasImage = computed(() => !!props.currentUrl)
const hasPreviewing = computed(() => !!previewUrl.value)

function openFilePicker() {
  if (uploading.value) return
  fileInput.value?.click()
}

function onFileSelect(e: Event) {
  const file = (e.target as HTMLInputElement).files?.[0]
  if (!file) return

  if (file.size > MAX_SIZE) {
    toast.add({
      title: 'Arquivo muito grande',
      description: 'O tamanho maximo permitido e 5MB.',
      color: 'error'
    })
    resetInput()
    return
  }

  if (!file.type.startsWith('image/')) {
    toast.add({
      title: 'Formato invalido',
      description: 'Selecione um arquivo de imagem.',
      color: 'error'
    })
    resetInput()
    return
  }

  selectedFile.value = file
  previewUrl.value = URL.createObjectURL(file)
}

function confirmUpload() {
  if (!selectedFile.value) return
  uploading.value = true
  emit('upload', selectedFile.value)
}

function cancelPreview() {
  if (previewUrl.value) {
    URL.revokeObjectURL(previewUrl.value)
  }
  previewUrl.value = null
  selectedFile.value = null
  resetInput()
}

function onRemove() {
  cancelPreview()
  emit('remove')
}

function resetInput() {
  if (fileInput.value) {
    fileInput.value.value = ''
  }
}

function finishUpload() {
  uploading.value = false
  if (previewUrl.value) {
    URL.revokeObjectURL(previewUrl.value)
  }
  previewUrl.value = null
  selectedFile.value = null
  resetInput()
}

function failUpload() {
  uploading.value = false
}

defineExpose({ finishUpload, failUpload })

onBeforeUnmount(() => {
  if (previewUrl.value) {
    URL.revokeObjectURL(previewUrl.value)
  }
})
</script>

<template>
  <div class="inline-flex flex-col items-center gap-3">
    <div class="relative group">
      <!-- Empty state: no current avatar and no preview -->
      <button
        v-if="!hasImage && !hasPreviewing"
        type="button"
        class="rounded-full border-2 border-dashed border-white/[0.12] bg-white/[0.03] flex flex-col items-center justify-center gap-1.5 cursor-pointer transition-all hover:border-white/[0.2] hover:bg-white/[0.05]"
        :style="sizeStyle"
        @click="openFilePicker"
      >
        <UIcon
          name="i-lucide-camera"
          class="w-6 h-6 text-white/20"
        />
        <span class="text-[10px] font-bold text-white/25 uppercase tracking-wider">Upload</span>
      </button>

      <!-- Preview state: file selected, not yet confirmed -->
      <div
        v-else-if="hasPreviewing"
        class="relative"
      >
        <div
          class="rounded-full overflow-hidden border-2 border-white/[0.15]"
          :style="sizeStyle"
        >
          <img
            :src="previewUrl!"
            alt="Preview do avatar"
            class="w-full h-full object-cover"
          >
          <!-- Uploading overlay -->
          <div
            v-if="uploading"
            class="absolute inset-0 rounded-full bg-black/60 flex items-center justify-center"
          >
            <UIcon
              name="i-lucide-loader-2"
              class="w-6 h-6 text-white animate-spin"
            />
          </div>
        </div>
      </div>

      <!-- Current state: has existing avatar -->
      <div
        v-else
        class="relative"
      >
        <button
          type="button"
          class="rounded-full overflow-hidden border border-white/[0.08] cursor-pointer"
          :style="sizeStyle"
          @click="openFilePicker"
        >
          <img
            :src="currentUrl!"
            alt="Avatar atual"
            class="w-full h-full object-cover"
          >
          <!-- Hover overlay -->
          <div class="absolute inset-0 rounded-full bg-black/50 opacity-0 group-hover:opacity-100 flex items-center justify-center transition-opacity">
            <UIcon
              name="i-lucide-pencil"
              class="w-5 h-5 text-white/70"
            />
          </div>
        </button>

        <!-- Remove button -->
        <button
          type="button"
          class="absolute -top-1 -right-1 w-6 h-6 rounded-full bg-white/[0.06] border border-white/[0.1] flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity hover:bg-red-500/20 hover:border-red-500/30"
          title="Remover avatar"
          @click.stop="onRemove"
        >
          <UIcon
            name="i-lucide-x"
            class="w-3 h-3 text-white/40"
          />
        </button>
      </div>

      <!-- Hidden file input -->
      <input
        ref="fileInput"
        type="file"
        accept="image/*"
        class="hidden"
        @change="onFileSelect"
      >
    </div>

    <!-- Action buttons for preview state -->
    <div
      v-if="hasPreviewing && !uploading"
      class="flex items-center gap-2"
    >
      <UButton
        label="Salvar"
        color="neutral"
        variant="outline"
        size="xs"
        icon="i-lucide-check"
        @click="confirmUpload"
      />
      <UButton
        label="Cancelar"
        color="neutral"
        variant="ghost"
        size="xs"
        @click="cancelPreview"
      />
    </div>

    <!-- Loading indicator for upload -->
    <p
      v-if="uploading"
      class="text-[10px] font-bold text-white/30 uppercase tracking-wider"
    >
      Enviando...
    </p>
  </div>
</template>
