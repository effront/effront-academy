<script setup lang="ts">
const { $api } = useApi()
const route = useRoute()

const query = ref((route.query.q as string) || '')
const searching = ref(false)

interface SearchResult {
  lessons: Array<{ hashid: string, title: string, slug: string, access_level: string, duration_minutes: number | null }>
  learning_paths: Array<{ hashid: string, slug: string, title: string, difficulty: string }>
}

const results = ref<SearchResult | null>(null)

async function search() {
  const q = query.value.trim()
  if (!q) return

  searching.value = true
  try {
    results.value = await $api<SearchResult>(`/v1/search?q=${encodeURIComponent(q)}`)
  } finally {
    searching.value = false
  }
}

if (route.query.q) {
  search()
}

const accessLabel: Record<string, string> = {
  free: 'Grátis',
  essential: 'Essencial',
  complete: 'Completo'
}

const accessColor: Record<string, string> = {
  free: 'bg-green-500/10 text-green-400 border-green-500/20',
  essential: 'bg-yellow-500/10 text-yellow-400 border-yellow-500/20',
  complete: 'bg-purple-500/10 text-purple-400 border-purple-500/20'
}

const difficultyLabel: Record<string, string> = {
  beginner: 'Iniciante',
  intermediate: 'Intermediário',
  advanced: 'Avançado'
}

const difficultyColor: Record<string, string> = {
  beginner: 'bg-green-500/10 text-green-400 border-green-500/20',
  intermediate: 'bg-yellow-500/10 text-yellow-400 border-yellow-500/20',
  advanced: 'bg-red-500/10 text-red-400 border-red-500/20'
}
</script>

<template>
  <div class="min-h-screen ef-page-glow">
    <!-- Hero search -->
    <div class="relative overflow-hidden border-b border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_top,_rgba(255,255,255,0.02)_0%,transparent_60%)]" />
      <div class="relative max-w-4xl mx-auto px-6 pt-16 pb-12">
        <div class="text-center mb-8">
          <h1
            class="text-3xl font-extrabold tracking-tight text-white mb-2"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Buscar conteúdo
          </h1>
          <p class="text-sm text-white/40">
            Encontre aulas, trilhas e laboratórios
          </p>
        </div>

        <form
          class="flex gap-3 max-w-2xl mx-auto"
          @submit.prevent="search"
        >
          <div class="flex-1 relative">
            <UIcon
              name="i-lucide-search"
              class="absolute left-4 top-1/2 -translate-y-1/2 w-4 h-4 text-white/20"
            />
            <input
              v-model="query"
              type="text"
              placeholder="O que você quer aprender?"
              class="w-full ef-card ef-card-line pl-11 pr-4 py-3.5 text-sm text-white placeholder-white/25 focus:outline-none focus:border-white/[0.15] transition-colors"
            >
          </div>
          <button
            type="submit"
            :disabled="searching"
            class="px-6 py-3.5 rounded-xl bg-white text-black font-bold text-sm transition-all duration-200 hover:bg-white/90 hover:shadow-[0_0_15px_rgba(255,255,255,0.1)] disabled:opacity-50"
          >
            <span
              v-if="searching"
              class="flex items-center gap-2"
            >
              <UIcon
                name="i-lucide-loader-2"
                class="w-4 h-4 animate-spin"
              />
            </span>
            <span v-else>Buscar</span>
          </button>
        </form>
      </div>
    </div>

    <!-- Results -->
    <div class="max-w-4xl mx-auto px-6 py-10">
      <div v-if="results">
        <!-- Trilhas results -->
        <div
          v-if="results.learning_paths.length"
          class="mb-12"
        >
          <div class="flex items-center gap-3 mb-5">
            <div class="w-8 h-8 rounded-lg bg-white/5 border border-white/[0.08] flex items-center justify-center">
              <UIcon
                name="i-lucide-route"
                class="w-4 h-4 text-white/40"
              />
            </div>
            <div>
              <h2 class="text-sm font-bold text-white">
                Trilhas
              </h2>
              <p class="text-[10px] text-white/25">
                {{ results.learning_paths.length }} {{ results.learning_paths.length === 1 ? 'resultado' : 'resultados' }}
              </p>
            </div>
          </div>
          <div class="grid gap-3 sm:grid-cols-2">
            <NuxtLink
              v-for="path in results.learning_paths"
              :key="path.hashid"
              :to="`/trilhas/${path.slug}`"
              class="group flex items-center gap-4 p-5 ef-card"
            >
              <div class="w-10 h-10 rounded-lg bg-white/5 border border-white/[0.08] flex items-center justify-center shrink-0 group-hover:border-white/[0.14]">
                <UIcon
                  name="i-lucide-map"
                  class="w-5 h-5 text-white/30"
                />
              </div>
              <div class="flex-1 min-w-0">
                <h3 class="text-sm font-bold text-white truncate group-hover:text-white/90">{{ path.title }}</h3>
                <span
                  class="inline-flex items-center mt-1 px-2 py-0.5 rounded border text-[9px] font-bold tracking-wider uppercase"
                  :class="difficultyColor[path.difficulty] || 'text-white/30'"
                >
                  {{ difficultyLabel[path.difficulty] || path.difficulty }}
                </span>
              </div>
              <UIcon
                name="i-lucide-chevron-right"
                class="w-4 h-4 text-white/10 group-hover:text-white/30 shrink-0"
              />
            </NuxtLink>
          </div>
        </div>

        <!-- Lesson results -->
        <div v-if="results.lessons.length">
          <div class="flex items-center gap-3 mb-5">
            <div class="w-8 h-8 rounded-lg bg-white/5 border border-white/[0.08] flex items-center justify-center">
              <UIcon
                name="i-lucide-book-open"
                class="w-4 h-4 text-white/40"
              />
            </div>
            <div>
              <h2 class="text-sm font-bold text-white">
                Aulas
              </h2>
              <p class="text-[10px] text-white/25">
                {{ results.lessons.length }} {{ results.lessons.length === 1 ? 'resultado' : 'resultados' }}
              </p>
            </div>
          </div>
          <div class="flex flex-col gap-2">
            <NuxtLink
              v-for="lesson in results.lessons"
              :key="lesson.hashid"
              :to="`/aulas/${lesson.hashid}`"
              class="group flex items-center gap-4 p-4 ef-card"
            >
              <div class="w-8 h-8 rounded-lg bg-white/5 border border-white/[0.08] flex items-center justify-center shrink-0">
                <UIcon
                  name="i-lucide-file-text"
                  class="w-4 h-4 text-white/25"
                />
              </div>
              <div class="flex-1 min-w-0">
                <h3 class="text-sm font-bold text-white truncate group-hover:text-white/90">{{ lesson.title }}</h3>
                <div class="flex items-center gap-3 mt-1">
                  <span
                    v-if="lesson.duration_minutes"
                    class="text-[10px] text-white/20 flex items-center gap-1"
                  >
                    <UIcon
                      name="i-lucide-clock"
                      class="w-3 h-3"
                    />
                    {{ lesson.duration_minutes }}min
                  </span>
                </div>
              </div>
              <span
                v-if="lesson.access_level"
                class="text-[9px] font-bold tracking-wider uppercase px-2 py-0.5 rounded border shrink-0"
                :class="accessColor[lesson.access_level] || 'text-white/30 border-white/[0.08]'"
              >
                {{ accessLabel[lesson.access_level] || lesson.access_level }}
              </span>
              <UIcon
                name="i-lucide-chevron-right"
                class="w-4 h-4 text-white/10 group-hover:text-white/30 shrink-0"
              />
            </NuxtLink>
          </div>
        </div>

        <!-- No results -->
        <div
          v-if="!results.lessons.length && !results.learning_paths.length"
          class="text-center py-16"
        >
          <div class="w-16 h-16 rounded-2xl bg-white/5 border border-white/[0.08] flex items-center justify-center mx-auto mb-5">
            <UIcon
              name="i-lucide-search-x"
              class="w-8 h-8 text-white/15"
            />
          </div>
          <h3 class="text-lg font-bold text-white/60 mb-2">
            Nenhum resultado
          </h3>
          <p class="text-sm text-white/30">
            Não encontramos nada para "{{ query }}". Tente outro termo.
          </p>
        </div>
      </div>

      <!-- Initial state -->
      <div
        v-else
        class="text-center py-16"
      >
        <div class="w-16 h-16 rounded-2xl bg-white/5 border border-white/[0.08] flex items-center justify-center mx-auto mb-5">
          <img
            src="/icons/search.svg"
            alt=""
            class="w-7 h-7 invert opacity-15"
          >
        </div>
        <h3 class="text-lg font-bold text-white/40 mb-2">
          Busque por conteúdo
        </h3>
        <p class="text-sm text-white/20">
          Digite o nome de uma aula, trilha ou tópico de segurança
        </p>
      </div>
    </div>
  </div>
</template>
