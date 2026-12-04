<script setup lang="ts">
const { isLoggedIn } = useAuth()
const { $api } = useApi()

const { data: paths } = await useAsyncData('paths', () =>
  $api<Array<{ hashid: string, title: string, slug: string, description: string, difficulty: string, estimated_hours: number, lessons?: Array<unknown> }>>('/v1/learning_paths')
)

const { data: searchSample } = await useAsyncData('popular-lessons', () =>
  $api<{ lessons: Array<{ hashid: string, title: string, slug: string, access_level: string, duration_minutes: number | null, xp: number | null }> }>('/v1/search?q=').catch(() => ({ lessons: [] })),
{ default: () => ({ lessons: [] }) }
)

const popularLessons = computed(() => (searchSample.value?.lessons || []).slice(0, 4))

const difficultyLabel: Record<string, string> = {
  beginner: 'Iniciante',
  intermediate: 'Intermediário',
  advanced: 'Avançado'
}

const pathImages: Record<string, string> = {
  'fundamentos-ti-seguranca': '/images/threat-hunting-detection.png',
  'seguranca-ofensiva-essencial': '/images/vulnerability-assessment.png',
  'do-zero-ao-pentest': '/images/attack-surface-mapping.png',
  'pentest-web': '/images/web-api-pentesting.png',
  'red-team-fundamentals': '/images/reverse-engineering.png'
}

const features = [
  { icon: '/icons/terminal.svg', title: 'Conteúdo prático', desc: 'Laboratório em cada aula com comandos reais, ferramentas reais e verificação de execução.' },
  { icon: '/icons/gauge.svg', title: 'Do zero ao pentest', desc: 'Trilhas estruturadas que levam de fundamentos de redes até red team e bug bounty.' },
  { icon: '/icons/bug.svg', title: 'Open source', desc: 'Baseado no RoadMapPentest, com fontes primárias e conteúdo verificado pela comunidade.' },
  { icon: '/icons/graduation-cap.svg', title: 'Certificados', desc: 'Comprove seu conhecimento ao completar cada trilha com certificado verificável.' }
]

const steps = [
  { num: '01', title: 'Escolha uma trilha', desc: 'Selecione uma trilha que se encaixa no seu nível e objetivo.', icon: 'i-lucide-route' },
  { num: '02', title: 'Complete as aulas', desc: 'Estude o conteúdo, execute os labs e marque cada aula como concluída.', icon: 'i-lucide-terminal' },
  { num: '03', title: 'Ganhe o certificado', desc: 'Ao completar todas as aulas da trilha, seu certificado é emitido automaticamente.', icon: 'i-lucide-award' }
]
</script>

<template>
  <div class="landing-page">
    <!-- ==================== HERO ==================== -->
    <section class="relative overflow-hidden border-b border-white/[0.08]">
      <!-- Animated gradient mesh background -->
      <div class="hero-gradient absolute inset-0 pointer-events-none" />
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_top_left,rgba(255,255,255,0.04)_0%,transparent_50%)] pointer-events-none" />
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_bottom_right,rgba(255,255,255,0.02)_0%,transparent_50%)] pointer-events-none" />

      <div class="relative max-w-6xl mx-auto px-6 py-24 lg:py-32">
        <div class="grid lg:grid-cols-2 gap-12 items-center">
          <!-- Left: text -->
          <div>
            <h1
              class="text-4xl sm:text-5xl lg:text-6xl font-extrabold tracking-tight leading-[1.08] text-white mb-6"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Aprenda<br>
              <span class="hero-text-gradient">Segurança Ofensiva</span>
            </h1>

            <p class="text-base sm:text-lg text-white/45 max-w-[44ch] leading-relaxed mb-8">
              Formação prática em pentest com laboratório, verificação e fonte primária em cada aula. Método, não atalho.
            </p>

            <div class="flex items-center gap-4 mb-12">
              <template v-if="isLoggedIn">
                <NuxtLink
                  to="/dashboard"
                  class="hero-cta-btn inline-flex items-center gap-2 px-7 py-3.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_30px_rgba(255,255,255,0.2)]"
                >
                  <UIcon
                    name="i-lucide-layout-dashboard"
                    class="w-4 h-4"
                  />
                  Ir pro dashboard
                </NuxtLink>
                <NuxtLink
                  to="/trilhas"
                  class="text-sm text-white/40 hover:text-white/70 transition-colors font-medium"
                >
                  Ver trilhas
                  <UIcon
                    name="i-lucide-arrow-right"
                    class="w-3.5 h-3.5 inline ml-1"
                  />
                </NuxtLink>
              </template>
              <template v-else>
                <NuxtLink
                  to="/register"
                  class="hero-cta-btn inline-flex items-center gap-2 px-7 py-3.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_30px_rgba(255,255,255,0.2)]"
                >
                  <UIcon
                    name="i-lucide-play"
                    class="w-4 h-4"
                  />
                  Começar grátis
                </NuxtLink>
                <NuxtLink
                  to="/trilhas"
                  class="text-sm text-white/40 hover:text-white/70 transition-colors font-medium"
                >
                  Ver trilhas
                  <UIcon
                    name="i-lucide-arrow-right"
                    class="w-3.5 h-3.5 inline ml-1"
                  />
                </NuxtLink>
              </template>
            </div>

            <!-- Stats with animated counters -->
            <div class="flex items-center gap-6 sm:gap-8 flex-wrap">
              <div class="stat-counter">
                <p class="text-3xl font-extrabold text-white tabular-nums">
                  62
                </p>
                <p class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/25 mt-0.5">
                  Aulas
                </p>
              </div>
              <div class="w-px h-10 bg-gradient-to-b from-transparent via-white/[0.12] to-transparent" />
              <div class="stat-counter">
                <p class="text-3xl font-extrabold text-white tabular-nums">
                  10
                </p>
                <p class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/25 mt-0.5">
                  Módulos
                </p>
              </div>
              <div class="w-px h-10 bg-gradient-to-b from-transparent via-white/[0.12] to-transparent" />
              <div class="stat-counter">
                <p class="text-3xl font-extrabold text-white tabular-nums">
                  {{ paths?.length || 5 }}
                </p>
                <p class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/25 mt-0.5">
                  Trilhas
                </p>
              </div>
              <div class="w-px h-10 bg-gradient-to-b from-transparent via-white/[0.12] to-transparent" />
              <div class="stat-counter">
                <p class="text-3xl font-extrabold text-white tabular-nums">
                  100%
                </p>
                <p class="text-[10px] font-bold tracking-[0.15em] uppercase text-white/25 mt-0.5">
                  Prático
                </p>
              </div>
            </div>
          </div>

          <!-- Right: hero illustration -->
          <div class="hidden lg:flex items-center justify-center">
            <div class="relative">
              <div class="absolute -inset-12 bg-[radial-gradient(circle,rgba(255,255,255,0.03)_0%,transparent_70%)]" />
              <img
                src="/illustrations/hero.svg"
                alt=""
                class="hero-float w-full max-w-[460px] opacity-80"
                draggable="false"
              >
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== TRILHAS ==================== -->
    <section
      class="py-24 px-6 relative"
      style="background: radial-gradient(circle 700px at 70% 300px, rgba(255,255,255,0.02) 0%, transparent 70%);"
    >
      <div class="max-w-6xl mx-auto">
        <div class="flex items-end justify-between mb-12">
          <div>
            <p class="text-[10px] font-bold tracking-[0.2em] uppercase text-white/25 mb-3">
              Trilhas de aprendizado
            </p>
            <h2
              class="text-3xl font-extrabold tracking-tight text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Escolha seu caminho
            </h2>
          </div>
          <NuxtLink
            to="/trilhas"
            class="hidden sm:flex items-center gap-1.5 text-xs text-white/30 hover:text-white/60 transition-colors font-medium"
          >
            Ver todas
            <UIcon
              name="i-lucide-arrow-right"
              class="w-3.5 h-3.5"
            />
          </NuxtLink>
        </div>

        <div
          v-if="paths?.length"
          class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3"
        >
          <NuxtLink
            v-for="path in paths"
            :key="path.hashid"
            :to="`/trilhas/${path.slug}`"
            class="group relative block ef-card"
          >
            <!-- Image header -->
            <div class="relative h-36 overflow-hidden">
              <img
                :src="pathImages[path.slug] || '/images/attack-surface-mapping.png'"
                :alt="path.title"
                class="absolute inset-0 w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
              >
              <div class="absolute inset-0 bg-gradient-to-t from-[#0a0a0a] via-[#0a0a0a]/60 to-transparent" />
              <div class="absolute bottom-3 left-4">
                <span
                  class="inline-flex items-center px-2 py-0.5 rounded text-[9px] font-bold tracking-wider uppercase border"
                  :class="{
                    'text-green-400 bg-green-500/10 border-green-500/20': path.difficulty === 'beginner',
                    'text-yellow-400 bg-yellow-500/10 border-yellow-500/20': path.difficulty === 'intermediate',
                    'text-red-400 bg-red-500/10 border-red-500/20': path.difficulty === 'advanced'
                  }"
                >
                  {{ difficultyLabel[path.difficulty] || path.difficulty }}
                </span>
              </div>
            </div>

            <!-- Content -->
            <div class="p-5">
              <h3
                class="text-base font-bold text-white mb-2 group-hover:text-white/90 transition-colors"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ path.title }}
              </h3>
              <p
                v-if="path.description"
                class="text-xs text-white/35 line-clamp-2 leading-relaxed mb-4"
              >
                {{ path.description }}
              </p>
              <div class="flex items-center gap-4 pt-3 border-t border-white/[0.08]">
                <span class="text-[10px] text-white/25 flex items-center gap-1">
                  <UIcon
                    name="i-lucide-clock"
                    class="w-3 h-3"
                  />
                  {{ path.estimated_hours }}h
                </span>
                <span class="text-[10px] text-white/25 flex items-center gap-1">
                  <UIcon
                    name="i-lucide-graduation-cap"
                    class="w-3 h-3"
                  />
                  Certificado
                </span>
                <UIcon
                  name="i-lucide-arrow-right"
                  class="w-3.5 h-3.5 text-white/10 group-hover:text-white/40 ml-auto transition-all duration-300 group-hover:translate-x-0.5"
                />
              </div>
            </div>
          </NuxtLink>
        </div>

        <div class="sm:hidden mt-6 text-center">
          <NuxtLink
            to="/trilhas"
            class="text-xs text-white/30 hover:text-white/60"
          >Ver todas as trilhas</NuxtLink>
        </div>
      </div>
    </section>

    <!-- ==================== FEATURES ==================== -->
    <section class="py-24 px-6 relative border-t border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_center,rgba(255,255,255,0.015)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-6xl mx-auto">
        <div class="text-center mb-14">
          <p class="text-[10px] font-bold tracking-[0.2em] uppercase text-white/25 mb-3">
            Por que a Effront
          </p>
          <h2
            class="text-3xl font-extrabold tracking-tight text-white"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Feita para quem quer aprender de verdade
          </h2>
        </div>

        <div class="grid gap-5 sm:grid-cols-2">
          <div
            v-for="feature in features"
            :key="feature.title"
            class="feature-card group relative p-7 ef-card"
          >
            <div class="w-14 h-14 rounded-xl bg-white/[0.04] border border-white/[0.08] flex items-center justify-center mb-5 transition-all duration-300 group-hover:bg-white/[0.07] group-hover:border-white/[0.1] group-hover:scale-105">
              <img
                :src="feature.icon"
                :alt="feature.title"
                class="w-7 h-7 invert opacity-50 group-hover:opacity-70 transition-opacity"
              >
            </div>
            <h3
              class="text-base font-bold text-white mb-2"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ feature.title }}
            </h3>
            <p class="text-sm text-white/35 leading-relaxed">
              {{ feature.desc }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== HOW IT WORKS ==================== -->
    <section
      class="py-24 px-6 border-t border-white/[0.08]"
      style="background: radial-gradient(circle 500px at 30% 200px, rgba(255,255,255,0.015) 0%, transparent 70%);"
    >
      <div class="max-w-5xl mx-auto">
        <div class="text-center mb-14">
          <p class="text-[10px] font-bold tracking-[0.2em] uppercase text-white/25 mb-3">
            Como funciona
          </p>
          <h2
            class="text-3xl font-extrabold tracking-tight text-white"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Três passos para começar
          </h2>
        </div>

        <div class="relative">
          <!-- Connector line (desktop) -->
          <div class="hidden sm:block absolute top-10 left-[calc(16.67%+28px)] right-[calc(16.67%+28px)] h-px bg-gradient-to-r from-transparent via-white/[0.12] to-transparent" />

          <div class="grid gap-8 sm:grid-cols-3">
            <div
              v-for="step in steps"
              :key="step.num"
              class="relative text-center group"
            >
              <!-- Step circle -->
              <div class="relative mx-auto w-20 h-20 mb-6">
                <div class="absolute inset-0 rounded-full bg-gradient-to-br from-white/10 to-white/[0.02] border border-white/[0.08] group-hover:border-white/[0.14] transition-all duration-300 group-hover:shadow-[0_0_20px_rgba(255,255,255,0.05)]" />
                <div class="absolute inset-0 flex flex-col items-center justify-center">
                  <UIcon
                    :name="step.icon"
                    class="w-6 h-6 text-white/40 group-hover:text-white/60 transition-colors mb-0.5"
                  />
                  <span class="text-[9px] font-extrabold text-white/20 tracking-widest">{{ step.num }}</span>
                </div>
              </div>

              <h3
                class="text-sm font-bold text-white mb-2"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ step.title }}
              </h3>
              <p class="text-xs text-white/35 leading-relaxed max-w-[26ch] mx-auto">
                {{ step.desc }}
              </p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== POPULAR LESSONS ==================== -->
    <section
      v-if="popularLessons.length"
      class="py-24 px-6 border-t border-white/[0.08]"
    >
      <div class="max-w-6xl mx-auto">
        <div class="flex items-end justify-between mb-12">
          <div>
            <p class="text-[10px] font-bold tracking-[0.2em] uppercase text-white/25 mb-3">
              Destaque
            </p>
            <h2
              class="text-3xl font-extrabold tracking-tight text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              Aulas populares
            </h2>
          </div>
          <NuxtLink
            to="/busca"
            class="hidden sm:flex items-center gap-1.5 text-xs text-white/30 hover:text-white/60 transition-colors font-medium"
          >
            Buscar aulas
            <UIcon
              name="i-lucide-arrow-right"
              class="w-3.5 h-3.5"
            />
          </NuxtLink>
        </div>

        <div class="grid gap-4 sm:grid-cols-2">
          <NuxtLink
            v-for="lesson in popularLessons"
            :key="lesson.hashid"
            :to="`/aulas/${lesson.hashid}`"
            class="group flex items-center gap-5 p-5 ef-card"
          >
            <div class="w-11 h-11 rounded-lg bg-white/[0.04] border border-white/[0.08] flex items-center justify-center shrink-0 group-hover:border-white/[0.14] transition-colors">
              <UIcon
                name="i-lucide-terminal"
                class="w-5 h-5 text-white/25 group-hover:text-white/40 transition-colors"
              />
            </div>
            <div class="flex-1 min-w-0">
              <h3 class="text-sm font-bold text-white truncate group-hover:text-white/90 transition-colors">{{ lesson.title }}</h3>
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
                <span
                  v-if="lesson.xp"
                  class="text-[10px] text-white/20 flex items-center gap-1"
                >
                  <UIcon
                    name="i-lucide-zap"
                    class="w-3 h-3"
                  />
                  {{ lesson.xp }} XP
                </span>
              </div>
            </div>
            <span
              v-if="lesson.access_level === 'free'"
              class="text-[9px] font-bold tracking-wider uppercase px-2 py-0.5 rounded bg-green-500/10 text-green-400 border border-green-500/20 shrink-0"
            >
              Grátis
            </span>
            <UIcon
              name="i-lucide-chevron-right"
              class="w-4 h-4 text-white/10 group-hover:text-white/30 transition-all shrink-0"
            />
          </NuxtLink>
        </div>
      </div>
    </section>

    <!-- ==================== FINAL CTA ==================== -->
    <section class="relative py-28 px-6 border-t border-white/[0.08] overflow-hidden">
      <!-- Background decoration -->
      <div class="absolute right-0 top-1/2 -translate-y-1/2 opacity-[0.04] pointer-events-none hidden lg:block">
        <img
          src="/illustrations/penetration.svg"
          alt=""
          class="w-[500px]"
          draggable="false"
        >
      </div>
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_bottom,rgba(255,255,255,0.02)_0%,transparent_60%)] pointer-events-none" />

      <div class="relative max-w-2xl mx-auto text-center">
        <h2
          class="text-3xl sm:text-4xl font-extrabold tracking-tight text-white mb-5"
          style="font-family: 'Bricolage Grotesque', sans-serif;"
        >
          Comece sua jornada em segurança
        </h2>
        <p class="text-sm text-white/35 mb-10 max-w-[40ch] mx-auto leading-relaxed">
          Crie sua conta gratuita e tenha acesso imediato às aulas livres, trilhas e laboratórios.
        </p>
        <div class="flex gap-4 justify-center">
          <template v-if="isLoggedIn">
            <NuxtLink
              to="/dashboard"
              class="hero-cta-btn inline-flex items-center gap-2 px-7 py-3.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_30px_rgba(255,255,255,0.2)]"
            >
              Ir pro dashboard
            </NuxtLink>
          </template>
          <template v-else>
            <NuxtLink
              to="/register"
              class="hero-cta-btn inline-flex items-center gap-2 px-7 py-3.5 rounded-lg bg-white text-black font-bold text-sm transition-all duration-300 hover:shadow-[0_0_30px_rgba(255,255,255,0.2)]"
            >
              <UIcon
                name="i-lucide-rocket"
                class="w-4 h-4"
              />
              Criar conta grátis
            </NuxtLink>
            <NuxtLink
              to="/login"
              class="inline-flex items-center gap-2 px-6 py-3.5 rounded-lg border border-white/[0.08] text-white/50 font-bold text-sm transition-all duration-200 hover:border-white/[0.14] hover:text-white/70"
            >
              Já tenho conta
            </NuxtLink>
          </template>
        </div>
      </div>
    </section>

    <!-- ==================== POWERED BY ==================== -->
    <div class="border-t border-white/[0.08] py-6 px-6">
      <div class="max-w-6xl mx-auto flex items-center justify-center gap-3">
        <img
          src="/logos/effront-mark.png"
          alt="Effront"
          class="w-5 h-5 opacity-30"
        >
        <span class="text-[10px] text-white/20 tracking-wider uppercase font-medium">Powered by Effront Cybersecurity</span>
      </div>
    </div>
  </div>
</template>

<style scoped>
.hero-gradient {
  background:
    radial-gradient(circle 600px at 25% 30%, rgba(255, 255, 255, 0.04) 0%, rgba(255, 255, 255, 0.015) 30%, transparent 70%),
    radial-gradient(circle 500px at 75% 60%, rgba(255, 255, 255, 0.025) 0%, rgba(255, 255, 255, 0.01) 30%, transparent 70%),
    radial-gradient(circle 900px at 50% 100%, rgba(255, 255, 255, 0.015) 0%, transparent 60%);
  animation: gradientShift 16s ease-in-out infinite alternate;
}

@keyframes gradientShift {
  0% {
    opacity: 0.7;
    transform: scale(1) translate(0, 0);
  }
  100% {
    opacity: 1;
    transform: scale(1.08) translate(-15px, 8px);
  }
}

.hero-text-gradient {
  background: linear-gradient(135deg, #ffffff 0%, rgba(255, 255, 255, 0.6) 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.hero-cta-btn {
  position: relative;
}
.hero-cta-btn::after {
  content: '';
  position: absolute;
  inset: -1px;
  border-radius: 9px;
  background: linear-gradient(135deg, rgba(255,255,255,0.3), rgba(255,255,255,0));
  z-index: -1;
  opacity: 0;
  transition: opacity 0.3s;
}
.hero-cta-btn:hover::after {
  opacity: 1;
}

.hero-float {
  animation: heroFloat 6s ease-in-out infinite;
}
@keyframes heroFloat {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-12px); }
}

.stat-counter {
  animation: fadeUp 0.6s ease-out both;
}
.stat-counter:nth-child(1) { animation-delay: 0.1s; }
.stat-counter:nth-child(3) { animation-delay: 0.2s; }
.stat-counter:nth-child(5) { animation-delay: 0.3s; }
.stat-counter:nth-child(7) { animation-delay: 0.4s; }

@keyframes fadeUp {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.feature-card::before {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: 12px;
  background: radial-gradient(ellipse at top left, rgba(255,255,255,0.02) 0%, transparent 50%);
  pointer-events: none;
  opacity: 0;
  transition: opacity 0.3s;
}
.feature-card:hover::before {
  opacity: 1;
}
</style>
