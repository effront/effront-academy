<script setup lang="ts">
const features = [
  { tag: 'Labs', icon: '/icons/terminal.svg', title: 'Conteúdo prático', desc: 'Laboratório em cada aula com comandos reais, ferramentas reais e verificação de execução.' },
  { tag: 'Trilhas', icon: '/icons/radar.svg', title: 'Do zero ao pentest', desc: 'Trilhas estruturadas que levam de fundamentos de redes até red team e bug bounty.' },
  { tag: 'Comunidade', icon: '/icons/shield-check.svg', title: 'Fonte verificada', desc: 'Baseado em experiência prática, fontes primárias (RFCs, NIST, OWASP, MITRE) e conteúdo validado pela comunidade.' },
  { tag: 'Certificação', icon: '/icons/graduation-cap.svg', title: 'Certificados', desc: 'Comprove seu conhecimento ao completar cada trilha com certificado verificável.' },
  { tag: 'Prática', icon: '/icons/target.svg', title: 'Aprenda fazendo', desc: 'Cada módulo tem desafios práticos que simulam cenários reais de segurança ofensiva.' },
  { tag: 'Progressão', icon: '/icons/flag.svg', title: 'Seu ritmo', desc: 'Avance no seu tempo com checkpoints claros e acompanhamento de progresso em cada trilha.' }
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
    <section class="relative overflow-hidden min-h-[420px] lg:min-h-[520px] flex items-center">
      <!-- Background banner image -->
      <img
        src="/images/hero-banner.webp"
        alt=""
        class="absolute inset-0 w-full h-full object-cover"
        draggable="false"
      >
      <!-- Subtle bottom gradient -->
      <div class="absolute inset-0 bg-gradient-to-t from-black via-transparent to-transparent" />
    </section>

    <!-- ==================== FEATURES (puzzle grid) ==================== -->
    <section class="py-24 px-6 relative border-t border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_center,rgba(255,255,255,0.015)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-6xl mx-auto">
        <div class="text-center mb-14">
          <div class="ef-kicker justify-center mb-3">
            Por que a Effront
          </div>
          <h2
            class="text-3xl font-extrabold tracking-tight text-white"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Feita para quem quer aprender de verdade
          </h2>
        </div>

        <div class="puzzle-grid">
          <article
            v-for="feature in features"
            :key="feature.title"
            class="puzzle-piece group"
          >
            <div class="puzzle-piece__glow" />
            <div class="puzzle-piece__inner">
              <img
                :src="feature.icon"
                :alt="feature.title"
                class="w-5 h-5 invert opacity-40 group-hover:opacity-60 transition-opacity mb-1"
              >
              <span
                class="puzzle-tag"
                style="font-family: 'JetBrains Mono', monospace;"
              >{{ feature.tag }}</span>
              <h3
                class="text-lg font-bold text-white tracking-tight"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ feature.title }}
              </h3>
              <p class="text-[13px] text-white/40 leading-relaxed">
                {{ feature.desc }}
              </p>
            </div>
          </article>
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
          <div class="ef-kicker justify-center mb-3">
            Como funciona
          </div>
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
                  <span
                    class="text-[9px] font-extrabold text-white/30 tracking-widest"
                    style="font-family: 'JetBrains Mono', monospace;"
                  >{{ step.num }}</span>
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
  </div>
</template>

<style scoped>
/* Puzzle grid - interlocking pieces feel */
.puzzle-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  border: 1px solid rgba(255,255,255,0.06);
  border-radius: 16px;
  overflow: hidden;
}

.puzzle-piece {
  position: relative;
  overflow: hidden;
  border: 1px solid rgba(255,255,255,0.06);
  margin: -0.5px;
  background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.03), transparent 58%),
              rgba(255,255,255,0.01);
  transition: background 0.3s ease;
}
.puzzle-piece:hover {
  background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.07), transparent 58%),
              rgba(255,255,255,0.025);
}

.puzzle-piece__glow {
  position: absolute;
  inset: 0;
  background: radial-gradient(90% 72% at 28% 18%, rgba(255,255,255,0.12), transparent 66%);
  opacity: 0;
  transition: opacity 0.3s ease;
  pointer-events: none;
}
.puzzle-piece:hover .puzzle-piece__glow {
  opacity: 1;
}

.puzzle-piece__inner {
  position: relative;
  z-index: 2;
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding: 28px 28px 32px;
}

.puzzle-tag {
  align-self: flex-start;
  font-size: 9.5px;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: rgba(255,255,255,0.5);
  background: rgba(255,255,255,0.06);
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 999px;
  padding: 3px 10px;
}

@media (max-width: 768px) {
  .puzzle-grid {
    grid-template-columns: 1fr;
  }
}
@media (min-width: 769px) and (max-width: 1024px) {
  .puzzle-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}
</style>
