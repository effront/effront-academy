<script setup>
const { user, isLoggedIn, isAdmin, logout } = useAuth()
const { $api } = useApi()

const sidebarOpen = ref(true)
const mobileSidebarOpen = ref(false)
const mobileSearchOpen = ref(false)

const userMenuOpen = ref(false)

const searchQuery = ref('')
const searchResults = ref(null)
const searchOpen = ref(false)
const searchLoading = ref(false)
let searchTimeout = null

function onSearchInput() {
  if (searchTimeout) clearTimeout(searchTimeout)
  const q = searchQuery.value.trim()
  if (!q) {
    searchResults.value = null
    searchOpen.value = false
    return
  }
  searchLoading.value = true
  searchOpen.value = true
  searchTimeout = setTimeout(async () => {
    try {
      searchResults.value = await $api(`/v1/search?q=${encodeURIComponent(q)}`)
    } catch {
      searchResults.value = null
    } finally {
      searchLoading.value = false
    }
  }, 300)
}

function submitSearch() {
  const q = searchQuery.value.trim()
  if (!q) return
  searchOpen.value = false
  navigateTo(`/busca?q=${encodeURIComponent(q)}`)
}

function goToResult(path) {
  searchOpen.value = false
  searchQuery.value = ''
  searchResults.value = null
  navigateTo(path)
}

function closeSearch() {
  setTimeout(() => {
    searchOpen.value = false
  }, 200)
}

useHead({
  meta: [
    { name: 'viewport', content: 'width=device-width, initial-scale=1' }
  ],
  link: [
    { rel: 'icon', href: '/logos/effront-mark.png' },
    { rel: 'preconnect', href: 'https://fonts.googleapis.com' },
    { rel: 'preconnect', href: 'https://fonts.gstatic.com', crossorigin: '' },
    { rel: 'stylesheet', href: 'https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@400;600;700;800&family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;700&display=swap' }
  ],
  htmlAttrs: {
    lang: 'pt-BR',
    class: 'dark'
  }
})

const title = 'Effront Academy'
const description = 'Plataforma de formação técnica em segurança cibernética'

useSeoMeta({
  title,
  description,
  ogTitle: title,
  ogDescription: description
})

const route = useRoute()
const isActive = path => route.path === path || route.path.startsWith(path + '/')

const fullWidthPages = ['/', '/login', '/register', '/forgot-password', '/conta']
const showSidebar = computed(() => isLoggedIn.value && !fullWidthPages.includes(route.path))
const authPages = ['/login', '/register', '/forgot-password']
const hideHeaderExtras = computed(() => authPages.includes(route.path) || route.path === '/')
const hideNavLinks = computed(() => authPages.includes(route.path))

const streakStatus = computed(() => user.value?.streak_status || 'inactive')

const streakFireClass = computed(() => {
  const s = streakStatus.value
  if (s === 'active' && (user.value?.current_streak || 0) >= 7) return 'drop-shadow-[0_0_6px_rgba(255,140,0,0.5)]'
  if (s === 'frozen') return 'drop-shadow-[0_0_6px_rgba(59,130,246,0.5)]'
  return ''
})

const streakFireStyle = computed(() => {
  const s = streakStatus.value
  if (s === 'frozen') return 'filter: hue-rotate(180deg) saturate(1.8) brightness(1.1)'
  if (s === 'inactive' || s === 'pending') return 'filter: grayscale(1) brightness(0.6) opacity(0.6)'
  return ''
})

const streakTextClass = computed(() => {
  const s = streakStatus.value
  const streak = user.value?.current_streak || 0
  if (s === 'frozen') return 'text-blue-400'
  if (s === 'active' && streak >= 30) return 'text-orange-400'
  if (s === 'active' && streak >= 7) return 'text-orange-300/80'
  if (s === 'active') return 'text-white/60'
  return 'text-white/25'
})

const streakTooltip = computed(() => {
  const s = streakStatus.value
  const streak = user.value?.current_streak || 0
  const freezes = user.value?.streak_freezes_available || 0
  if (s === 'frozen') return `Streak freeze ativo - ${streak} dias (${freezes} freezes restantes)`
  if (s === 'active') return `${streak} dias consecutivos`
  if (s === 'pending') return `${streak} dias - complete uma aula hoje para manter!`
  return 'Sem streak ativo'
})

const navSections = computed(() => {
  const sections = []

  if (isLoggedIn.value) {
    sections.push({
      label: 'GERAL',
      items: [
        { to: '/dashboard', label: 'Dashboard', icon: 'i-lucide-layout-dashboard', accent: 'bg-white/10 text-white/60' },
        { to: '/trilhas', label: 'Trilhas', icon: 'i-lucide-map', accent: 'bg-white/10 text-white/60' },
        { to: '/progresso', label: 'Progresso', icon: 'i-lucide-bar-chart-3', accent: 'bg-white/10 text-white/60' },
        { to: '/ferramentas', label: 'Ferramentas', icon: 'i-lucide-terminal', accent: 'bg-white/10 text-white/60' },
        { to: '/labs', label: 'Labs', icon: 'i-lucide-flask-conical', accent: 'bg-white/10 text-white/60' },
        { to: '/challenges', label: 'Challenges', icon: 'i-lucide-flag', accent: 'bg-white/10 text-white/60' },
        { to: '/certificacoes/ewpt', label: 'Certificação', icon: 'i-lucide-award', accent: 'bg-white/10 text-white/60' }
      ]
    })
  } else {
    sections.push({
      label: 'EXPLORAR',
      items: [
        { to: '/trilhas', label: 'Trilhas', icon: 'i-lucide-map', accent: 'bg-white/10 text-white/60' }
      ]
    })
  }

  if (isAdmin.value) {
    sections.push({
      label: 'ADMINISTRAÇÃO',
      items: [
        { to: '/admin', label: 'Painel', icon: 'i-lucide-shield', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/users', label: 'Usuários', icon: 'i-lucide-users', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/trilhas', label: 'Trilhas', icon: 'i-lucide-route', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/modulos', label: 'Módulos', icon: 'i-lucide-layers', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/aulas', label: 'Aulas', icon: 'i-lucide-book-open', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/imports', label: 'Importar', icon: 'i-lucide-upload', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/content', label: 'Pipeline', icon: 'i-lucide-git-branch', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/entitlements', label: 'Entitlements', icon: 'i-lucide-credit-card', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/lab-templates', label: 'Lab Templates', icon: 'i-lucide-box', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/lab-sessions', label: 'Lab Sessions', icon: 'i-lucide-activity', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/certificacoes', label: 'Certificações', icon: 'i-lucide-award', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/exames', label: 'Exames', icon: 'i-lucide-clipboard-check', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/vouchers', label: 'Vouchers', icon: 'i-lucide-ticket-check', accent: 'bg-white/10 text-white/60' },
        { to: '/admin/invite-codes', label: 'Convites', icon: 'i-lucide-ticket', accent: 'bg-white/10 text-white/60' }
      ]
    })
  }

  return sections
})

function closeMobile() {
  mobileSidebarOpen.value = false
}

watch(() => route.path, () => {
  mobileSidebarOpen.value = false
  mobileSearchOpen.value = false
  userMenuOpen.value = false
  searchOpen.value = false
  searchQuery.value = ''
  searchResults.value = null
})

if (import.meta.client) {
  const closeOnOutsideClick = (e) => {
    const el = e.target
    if (userMenuOpen.value && !el.closest('[data-user-menu]')) {
      userMenuOpen.value = false
    }
    if (searchOpen.value && !el.closest('[data-search-box]')) {
      searchOpen.value = false
    }
  }
  const focusSearch = () => document.querySelector('[data-search-box] input')?.focus()
  const onKeydown = (e) => {
    const inField = ['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement?.tagName)
    if ((e.ctrlKey || e.metaKey) && e.key === '/') {
      e.preventDefault()
      focusSearch()
      return
    }
    if (e.key === '/' && !inField) {
      e.preventDefault()
      focusSearch()
      return
    }
    if (e.key === 'Escape' && searchOpen.value) {
      searchOpen.value = false
      document.querySelector('[data-search-box] input')?.blur()
    }
  }
  onMounted(() => {
    document.addEventListener('click', closeOnOutsideClick)
    document.addEventListener('keydown', onKeydown)
  })
  onUnmounted(() => {
    document.removeEventListener('click', closeOnOutsideClick)
    document.removeEventListener('keydown', onKeydown)
  })
}
</script>

<template>
  <UApp>
    <!-- Top header bar -->
    <header
      class="fixed top-0 left-0 right-0 z-50 h-16 bg-black/95 backdrop-blur-md flex items-center px-4"
      style="border-bottom: 1px solid rgba(255,255,255,0.06); box-shadow: 0 1px 12px rgba(0,0,0,0.5), 0 1px 3px rgba(255,255,255,0.02);"
    >
      <div class="flex items-center gap-3">
        <button
          v-if="showSidebar"
          class="text-white/42 hover:text-white transition-colors lg:block hidden"
          @click="sidebarOpen = !sidebarOpen"
        >
          <UIcon
            name="i-lucide-panel-left"
            class="w-5 h-5"
          />
        </button>
        <button
          v-if="showSidebar"
          class="text-white/42 hover:text-white transition-colors lg:hidden"
          @click="mobileSidebarOpen = !mobileSidebarOpen"
        >
          <UIcon
            name="i-lucide-menu"
            class="w-5 h-5"
          />
        </button>
        <NuxtLink
          to="/"
          class="flex items-center gap-2"
        >
          <img
            src="/logos/effront-mark.png"
            alt="Effront"
            class="h-6 w-6 object-contain"
          >
          <span
            class="font-bold text-base tracking-tight text-white"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Academy
          </span>
        </NuxtLink>
      </div>

      <!-- Global search (authenticated only) -->
      <div
        v-if="isLoggedIn && !hideHeaderExtras"
        class="flex-1 justify-center px-4 hidden sm:flex"
      >
        <div
          class="relative w-full max-w-md"
          data-search-box
        >
          <form
            class="relative"
            @submit.prevent="submitSearch"
          >
            <UIcon
              name="i-lucide-search"
              class="absolute left-3 top-1/2 -translate-y-1/2 w-3.5 h-3.5 text-white/20"
            />
            <input
              v-model="searchQuery"
              type="text"
              placeholder="Buscar aulas, trilhas..."
              class="w-full bg-white/[0.04] border border-white/[0.06] rounded-lg pl-9 pr-3 py-1.5 text-xs text-white placeholder-white/25 focus:outline-none focus:border-white/15 focus:bg-white/[0.06] transition-all"
              @input="onSearchInput"
              @focus="searchQuery.trim() && searchResults ? searchOpen = true : null"
              @blur="closeSearch"
            >
            <span
              v-if="!searchQuery"
              class="absolute right-3 top-1/2 -translate-y-1/2 hidden sm:flex items-center gap-0.5"
            >
              <UKbd
                value="ctrl"
                size="sm"
              />
              <UKbd
                value="/"
                size="sm"
              />
            </span>
          </form>

          <Transition name="dropdown">
            <div
              v-if="searchOpen"
              class="absolute left-0 right-0 top-full mt-2 rounded-xl shadow-2xl shadow-black/60 overflow-hidden max-h-80 overflow-y-auto"
              style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08); backdrop-filter: blur(16px);"
            >
              <div
                v-if="searchLoading"
                class="flex items-center justify-center py-6"
              >
                <UIcon
                  name="i-lucide-loader-2"
                  class="w-4 h-4 animate-spin text-white/20"
                />
              </div>

              <template v-else-if="searchResults">
                <div
                  v-if="searchResults.learning_paths?.length"
                  class="p-2"
                >
                  <p class="text-[9px] font-bold tracking-widest uppercase text-white/20 px-2 mb-1">
                    Trilhas
                  </p>
                  <button
                    v-for="p in searchResults.learning_paths.slice(0, 4)"
                    :key="p.hashid"
                    class="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-left hover:bg-white/[0.05] transition-colors"
                    @mousedown.prevent="goToResult(`/trilhas/${p.slug}`)"
                  >
                    <UIcon
                      name="i-lucide-map"
                      class="w-3.5 h-3.5 text-white/25 shrink-0"
                    />
                    <span class="text-xs text-white/70 truncate">{{ p.title }}</span>
                  </button>
                </div>

                <div
                  v-if="searchResults.learning_paths?.length && searchResults.lessons?.length"
                  class="mx-3 border-t border-white/[0.04]"
                />

                <div
                  v-if="searchResults.lessons?.length"
                  class="p-2"
                >
                  <p class="text-[9px] font-bold tracking-widest uppercase text-white/20 px-2 mb-1">
                    Aulas
                  </p>
                  <button
                    v-for="l in searchResults.lessons.slice(0, 5)"
                    :key="l.hashid"
                    class="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-left hover:bg-white/[0.05] transition-colors"
                    @mousedown.prevent="goToResult(`/aulas/${l.hashid}`)"
                  >
                    <UIcon
                      name="i-lucide-file-text"
                      class="w-3.5 h-3.5 text-white/25 shrink-0"
                    />
                    <span class="text-xs text-white/70 truncate">{{ l.title }}</span>
                  </button>
                </div>

                <div
                  v-if="!searchResults.lessons?.length && !searchResults.learning_paths?.length"
                  class="py-6 text-center"
                >
                  <p class="text-xs text-white/25">
                    Nenhum resultado para "{{ searchQuery }}"
                  </p>
                </div>

                <div class="border-t border-white/[0.04] p-2">
                  <button
                    class="w-full flex items-center justify-center gap-2 px-3 py-2 rounded-lg text-xs text-white/30 hover:text-white/50 hover:bg-white/[0.03] transition-colors"
                    @mousedown.prevent="submitSearch"
                  >
                    <UIcon
                      name="i-lucide-arrow-right"
                      class="w-3 h-3"
                    />
                    Ver todos os resultados
                  </button>
                </div>
              </template>
            </div>
          </Transition>
        </div>
      </div>

      <div class="flex-1 sm:hidden" />
      <div class="hidden sm:block flex-1" />

      <div class="flex items-center gap-1.5">
        <template v-if="isLoggedIn">
          <!-- Privacy toggle -->
          <PrivacyToggle />

          <!-- Streak badge -->
          <div
            class="flex items-center gap-0.5 mr-1 cursor-default"
            :title="streakTooltip"
          >
            <video
              autoplay
              loop
              muted
              playsinline
              class="w-6 h-6 transition-all duration-300"
              :class="streakFireClass"
              :style="streakFireStyle"
            >
              <source
                src="/icons/fire-streak.webm"
                type="video/webm"
              >
            </video>
            <span
              class="text-xs font-bold tabular-nums transition-colors duration-300"
              :class="streakTextClass"
            >{{ user?.current_streak || 0 }}</span>
          </div>

          <div
            class="relative"
            data-user-menu
          >
            <button
              class="flex items-center gap-2 px-2.5 py-1.5 rounded-lg text-sm text-white/60 hover:text-white hover:bg-white/5 transition-all"
              @click.stop="userMenuOpen = !userMenuOpen"
            >
              <div class="w-7 h-7 rounded-full bg-white/8 overflow-hidden flex items-center justify-center privacy-sensitive">
                <img
                  v-if="user?.avatar_url"
                  :src="user.avatar_url"
                  alt=""
                  class="w-full h-full object-cover"
                >
                <UIcon
                  v-else
                  name="i-lucide-user"
                  class="w-3.5 h-3.5 text-white/50"
                />
              </div>
              <span class="hidden sm:inline text-xs font-medium privacy-sensitive">{{ user?.name?.split(' ')[0] }}</span>
              <UIcon
                name="i-lucide-chevron-down"
                class="w-3 h-3 text-white/30 transition-transform"
                :class="userMenuOpen ? 'rotate-180' : ''"
              />
            </button>

            <Transition name="dropdown">
              <div
                v-if="userMenuOpen"
                class="absolute right-0 top-full mt-2 w-48 py-1.5 rounded-xl shadow-2xl shadow-black/50 overflow-hidden"
                style="background: linear-gradient(150deg, rgba(20,20,20,0.98), rgba(10,10,10,0.98)); border: 1px solid rgba(255,255,255,0.08); backdrop-filter: blur(16px);"
              >
                <button
                  class="sm:hidden w-full flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                  @click="userMenuOpen = false; mobileSearchOpen = true"
                >
                  <UIcon
                    name="i-lucide-search"
                    class="w-4 h-4"
                  />
                  Buscar
                </button>
                <NuxtLink
                  to="/"
                  class="flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                  @click="userMenuOpen = false"
                >
                  <UIcon
                    name="i-lucide-home"
                    class="w-4 h-4"
                  />
                  Início
                </NuxtLink>
                <NuxtLink
                  to="/dashboard"
                  class="flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                  @click="userMenuOpen = false"
                >
                  <UIcon
                    name="i-lucide-layout-dashboard"
                    class="w-4 h-4"
                  />
                  Dashboard
                </NuxtLink>
                <NuxtLink
                  to="/trilhas"
                  class="flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                  @click="userMenuOpen = false"
                >
                  <UIcon
                    name="i-lucide-route"
                    class="w-4 h-4"
                  />
                  Trilhas
                </NuxtLink>
                <NuxtLink
                  :to="user?.username ? `/u/${user.username}` : '/conta'"
                  class="flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                  @click="userMenuOpen = false"
                >
                  <UIcon
                    name="i-lucide-user"
                    class="w-4 h-4"
                  />
                  Perfil
                </NuxtLink>
                <div class="mx-3 my-1 border-t border-white/[0.06]" />
                <NuxtLink
                  to="/conta"
                  class="flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/50 hover:text-white hover:bg-white/[0.05] transition-all"
                  @click="userMenuOpen = false"
                >
                  <UIcon
                    name="i-lucide-settings"
                    class="w-4 h-4"
                  />
                  Conta
                </NuxtLink>
                <button
                  class="w-full flex items-center gap-3 px-4 py-2.5 text-[13px] text-white/35 hover:text-white/60 hover:bg-white/[0.05] transition-all"
                  @click="logout"
                >
                  <UIcon
                    name="i-lucide-log-out"
                    class="w-4 h-4"
                  />
                  Sair
                </button>
              </div>
            </Transition>
          </div>
        </template>
        <template v-else-if="!hideNavLinks">
          <NuxtLink
            to="/trilhas"
            class="px-3 py-1.5 rounded-lg text-xs font-medium text-white/40 hover:text-white hover:bg-white/5 transition-all"
          >
            Trilhas
          </NuxtLink>
          <NuxtLink
            to="/login"
            class="px-3 py-1.5 rounded-lg text-xs font-medium text-white/50 hover:text-white hover:bg-white/5 transition-all"
          >
            Entrar
          </NuxtLink>
          <NuxtLink
            to="/register"
            class="px-4 py-1.5 rounded-lg text-xs font-bold bg-white text-black hover:bg-white/90 transition-all"
          >
            Criar conta
          </NuxtLink>
        </template>
      </div>
    </header>

    <!-- Mobile search overlay -->
    <Transition name="fade">
      <div
        v-if="mobileSearchOpen"
        class="fixed inset-0 z-50 bg-black/80 backdrop-blur-sm sm:hidden"
        @click="mobileSearchOpen = false"
      />
    </Transition>
    <div
      v-if="mobileSearchOpen"
      class="fixed top-16 left-0 right-0 z-50 p-3 sm:hidden"
      style="background: linear-gradient(180deg, rgba(8,8,8,0.98), rgba(3,3,3,0.95));"
    >
      <form
        class="relative"
        @submit.prevent="submitSearch; mobileSearchOpen = false"
      >
        <UIcon
          name="i-lucide-search"
          class="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-white/25"
        />
        <input
          v-model="searchQuery"
          type="text"
          placeholder="Buscar aulas, trilhas..."
          class="w-full bg-white/[0.06] border border-white/[0.08] rounded-lg pl-10 pr-3 py-2.5 text-sm text-white placeholder-white/25 focus:outline-none focus:border-white/15 focus:bg-white/[0.08] transition-all"
          autofocus
          @input="onSearchInput"
        >
      </form>
      <div
        v-if="searchOpen && searchResults"
        class="mt-2 rounded-xl shadow-2xl shadow-black/60 overflow-hidden max-h-60 overflow-y-auto"
        style="background: rgba(15,15,15,0.98); border: 1px solid rgba(255,255,255,0.08);"
      >
        <div
          v-if="searchResults.learning_paths?.length"
          class="p-2"
        >
          <p class="text-[9px] font-bold tracking-widest uppercase text-white/20 px-2 mb-1">
            Trilhas
          </p>
          <button
            v-for="p in searchResults.learning_paths.slice(0, 3)"
            :key="p.hashid"
            class="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-left hover:bg-white/[0.05] transition-colors"
            @mousedown.prevent="goToResult(`/trilhas/${p.slug}`); mobileSearchOpen = false"
          >
            <span class="text-sm text-white/80 truncate">{{ p.title }}</span>
          </button>
        </div>
        <div
          v-if="searchResults.lessons?.length"
          class="p-2"
        >
          <p class="text-[9px] font-bold tracking-widest uppercase text-white/20 px-2 mb-1">
            Aulas
          </p>
          <button
            v-for="l in searchResults.lessons.slice(0, 4)"
            :key="l.hashid"
            class="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-left hover:bg-white/[0.05] transition-colors"
            @mousedown.prevent="goToResult(`/aulas/${l.hashid}`); mobileSearchOpen = false"
          >
            <span class="text-sm text-white/80 truncate">{{ l.title }}</span>
          </button>
        </div>
        <div
          v-if="!searchResults.lessons?.length && !searchResults.learning_paths?.length"
          class="py-4 text-center"
        >
          <p class="text-xs text-white/25">
            Nenhum resultado para "{{ searchQuery }}"
          </p>
        </div>
      </div>
    </div>

    <!-- Mobile overlay -->
    <Transition name="fade">
      <div
        v-if="mobileSidebarOpen && showSidebar"
        class="fixed inset-0 z-40 bg-black/70 backdrop-blur-sm lg:hidden"
        @click="closeMobile"
      />
    </Transition>

    <!-- Sidebar -->
    <aside
      v-if="showSidebar"
      class="fixed top-16 bottom-0 z-50 w-44 overflow-y-auto transition-transform duration-200 flex flex-col"
      style="background: linear-gradient(180deg, rgba(8,8,8,0.98) 0%, rgba(3,3,3,0.98) 100%); border-right: 1px solid rgba(255,255,255,0.06); backdrop-filter: blur(12px);"
      :class="{
        '-translate-x-full': !mobileSidebarOpen,
        'translate-x-0': mobileSidebarOpen,
        'lg:translate-x-0': sidebarOpen,
        'lg:-translate-x-full': !sidebarOpen
      }"
    >
      <!-- Nav sections -->
      <nav class="flex-1 py-2 px-3">
        <div
          v-for="(section, si) in navSections"
          :key="section.label"
          class="mb-1"
        >
          <div
            v-if="si > 0"
            class="mx-3 my-2 border-t border-white/[0.04]"
          />
          <p class="text-[9px] font-bold tracking-[0.25em] uppercase text-white/15 px-3 mb-1.5 mt-2">
            {{ section.label }}
          </p>
          <NuxtLink
            v-for="item in section.items"
            :key="item.to"
            :to="item.to"
            class="group relative flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-all duration-150 mb-0.5"
            :class="isActive(item.to)
              ? 'bg-white/[0.07] text-white font-semibold'
              : 'text-white/40 hover:text-white/70 hover:bg-white/[0.03]'"
          >
            <UIcon
              :name="item.icon"
              class="w-5 h-5 shrink-0 transition-colors"
              :class="isActive(item.to) ? 'text-white/70' : 'text-white/25 group-hover:text-white/50'"
            />
            <span>{{ item.label }}</span>
          </NuxtLink>
        </div>
      </nav>
    </aside>

    <!-- Main content area -->
    <div
      class="pt-16 min-h-screen transition-all duration-200"
      :class="showSidebar && sidebarOpen ? 'lg:pl-44' : ''"
    >
      <UMain>
        <NuxtPage :transition="{ name: 'page', mode: 'out-in' }" />
      </UMain>

      <!-- Footer -->
      <footer class="border-t border-white/[0.06] mt-12">
        <div class="max-w-6xl mx-auto px-6 py-12">
          <div class="grid grid-cols-2 sm:grid-cols-4 gap-8 mb-10">
            <!-- Brand -->
            <div class="col-span-2 sm:col-span-1">
              <div class="flex items-center gap-2 mb-3">
                <img
                  src="/logos/effront-mark.png"
                  alt="Effront"
                  class="h-6 w-6 object-contain opacity-50"
                >
                <span
                  class="text-sm font-bold text-white/40"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  Academy
                </span>
              </div>
              <p class="text-xs text-white/25 leading-relaxed max-w-[26ch]">
                Formação prática em segurança ofensiva com labs reais.
              </p>
            </div>

            <!-- Plataforma -->
            <div>
              <p
                class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/30 mb-3"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                Plataforma
              </p>
              <div class="flex flex-col gap-2">
                <NuxtLink
                  to="/trilhas"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Trilhas
                </NuxtLink>
                <NuxtLink
                  to="/dashboard"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Dashboard
                </NuxtLink>
                <a
                  href="https://labs.effront.gg"
                  target="_blank"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Labs
                </a>
                <NuxtLink
                  to="/certificacoes/ewpt"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Certificação EWPT
                </NuxtLink>
              </div>
            </div>

            <!-- Recursos (autenticado) -->
            <div v-if="isLoggedIn">
              <p
                class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/30 mb-3"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                Recursos
              </p>
              <div class="flex flex-col gap-2">
                <NuxtLink
                  to="/ferramentas"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Ferramentas
                </NuxtLink>
                <NuxtLink
                  to="/certificados"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Certificados
                </NuxtLink>
                <NuxtLink
                  to="/ranking"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Ranking
                </NuxtLink>
              </div>
            </div>

            <!-- Legal -->
            <div>
              <p
                class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/30 mb-3"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                Legal
              </p>
              <div class="flex flex-col gap-2">
                <a
                  href="https://effront.gg/privacy"
                  target="_blank"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Privacidade
                </a>
                <a
                  href="https://effront.gg/#contato"
                  target="_blank"
                  class="text-xs text-white/25 hover:text-white/50 transition-colors"
                >
                  Contato
                </a>
              </div>
            </div>
          </div>

          <!-- Bottom bar -->
          <div class="pt-6 border-t border-white/[0.04] flex flex-col sm:flex-row items-center justify-between gap-3">
            <p class="text-[11px] text-white/15">
              {{ new Date().getFullYear() }} Effront Cybersecurity. Todos os direitos reservados.
            </p>
            <div class="flex items-center gap-4">
              <a
                href="https://github.com/effront"
                target="_blank"
                class="text-white/15 hover:text-white/35 transition-colors"
              >
                <UIcon
                  name="i-lucide-github"
                  class="w-4 h-4"
                />
              </a>
              <a
                href="https://x.com/effrontgg"
                target="_blank"
                class="text-white/15 hover:text-white/35 transition-colors"
              >
                <UIcon
                  name="i-lucide-twitter"
                  class="w-4 h-4"
                />
              </a>
              <a
                href="https://www.instagram.com/effront.gg/"
                target="_blank"
                class="text-white/15 hover:text-white/35 transition-colors"
              >
                <UIcon
                  name="i-lucide-instagram"
                  class="w-4 h-4"
                />
              </a>
              <a
                href="https://www.linkedin.com/company/effront"
                target="_blank"
                class="text-white/15 hover:text-white/35 transition-colors"
              >
                <UIcon
                  name="i-lucide-linkedin"
                  class="w-4 h-4"
                />
              </a>
              <a
                href="https://www.youtube.com/@effront"
                target="_blank"
                class="text-white/15 hover:text-white/35 transition-colors"
              >
                <UIcon
                  name="i-lucide-youtube"
                  class="w-4 h-4"
                />
              </a>
              <a
                href="https://labs.effront.gg"
                target="_blank"
                class="text-white/15 hover:text-white/35 transition-colors"
              >
                <UIcon
                  name="i-lucide-terminal"
                  class="w-4 h-4"
                />
              </a>
            </div>
          </div>
        </div>
      </footer>
    </div>

    <ClientOnly>
      <RightClickGuard />
    </ClientOnly>
  </UApp>
</template>

<style>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

.dropdown-enter-active {
  transition: opacity 0.15s ease, transform 0.15s ease;
}
.dropdown-leave-active {
  transition: opacity 0.1s ease, transform 0.1s ease;
}
.dropdown-enter-from {
  opacity: 0;
  transform: translateY(-4px) scale(0.97);
}
.dropdown-leave-to {
  opacity: 0;
  transform: translateY(-4px) scale(0.97);
}
</style>
