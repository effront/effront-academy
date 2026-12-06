<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const { $api } = useApi()

const serverError = ref(false)

interface Certificate {
  id: string
  code: string
  issued_at: string
  learning_path?: { title: string, slug: string }
}

const { data: certificates } = await useAsyncData('my-certificates', () =>
  $api<Certificate[]>('/v1/certificates').catch((e: unknown) => {
    const err = e as { status?: number, statusCode?: number }
    const status = err?.status || err?.statusCode || 0
    if (status >= 500 || status === 0) {
      serverError.value = true
    }
    return []
  }),
{ default: () => [] }
)

function copyToClipboard(text: string) {
  globalThis.navigator.clipboard.writeText(text)
}

function formatDate(iso: string) {
  return new Date(iso).toLocaleDateString('pt-BR', { day: '2-digit', month: '2-digit', year: 'numeric' })
}
</script>

<template>
  <div class="py-10 px-6">
    <div class="max-w-4xl mx-auto">
      <h1 class="text-2xl font-bold tracking-tight text-white mb-2">
        Certificados
      </h1>
      <p class="text-sm text-white/30 mb-8">
        Seus certificados de conclusão de trilha.
      </p>

      <!-- Server error banner -->
      <div
        v-if="serverError"
        class="mb-6 p-4 rounded-lg border border-red-500/20 bg-red-500/5 flex items-center gap-3"
      >
        <UIcon
          name="i-lucide-wifi-off"
          class="w-5 h-5 text-red-400 shrink-0"
        />
        <p class="text-sm text-red-300">
          Servidor indisponível, tente novamente em instantes
        </p>
      </div>

      <div
        v-if="certificates?.length"
        class="space-y-3"
      >
        <div
          v-for="cert in certificates"
          :key="cert.id"
          class="p-6 bg-white/[0.03] border border-white/[0.08] rounded-md flex items-center justify-between gap-4 flex-wrap"
        >
          <div class="flex items-center gap-4 min-w-0">
            <div class="w-12 h-12 rounded-md bg-white/5 border border-white/[0.08] flex items-center justify-center shrink-0">
              <UIcon
                name="i-lucide-award"
                class="w-6 h-6 text-white/40"
              />
            </div>
            <div class="min-w-0">
              <NuxtLink
                v-if="cert.learning_path"
                :to="`/trilhas/${cert.learning_path.slug}`"
                class="text-sm font-bold text-white hover:text-white/80 truncate block"
              >
                {{ cert.learning_path.title }}
              </NuxtLink>
              <p
                v-else
                class="text-sm font-bold text-white"
              >
                Certificado
              </p>
              <div class="flex items-center gap-3 mt-1">
                <span class="text-[10px] text-white/25 tabular-nums">{{ formatDate(cert.issued_at) }}</span>
                <span class="text-[10px] text-white/40 font-mono">{{ cert.code }}</span>
              </div>
            </div>
          </div>
          <div class="flex items-center gap-2">
            <UButton
              color="neutral"
              variant="ghost"
              size="xs"
              @click="copyToClipboard(cert.code)"
            >
              <UIcon
                name="i-lucide-copy"
                class="w-3.5 h-3.5"
              />
              Copiar código
            </UButton>
          </div>
        </div>
      </div>

      <div
        v-else
        class="border border-dashed border-white/[0.08] rounded-md p-12 text-center"
      >
        <UIcon
          name="i-lucide-award"
          class="w-10 h-10 text-white/15 mx-auto mb-4"
        />
        <p class="text-sm text-white/42 mb-2">
          Nenhum certificado ainda
        </p>
        <p class="text-xs text-white/25 mb-6">
          Complete uma trilha para ganhar seu primeiro certificado.
        </p>
        <UButton
          to="/trilhas"
          label="Ver trilhas"
          color="neutral"
          variant="outline"
          size="sm"
        />
      </div>
    </div>
  </div>
</template>
