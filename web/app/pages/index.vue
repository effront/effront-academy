<script setup lang="ts">
import { CAP_PUZZLE, CAP_PUZZLE_MOBILE } from '~/data/capPuzzle'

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

const d = CAP_PUZZLE
const m = CAP_PUZZLE_MOBILE

function pieceStyle(i: number) {
  const pd = d.pieces[i % d.pieces.length] ?? d.pieces[0]
  const pm = m.pieces[i % m.pieces.length] ?? m.pieces[0]
  return {
    '--ld': `${pd.left}%`,
    '--td': `${pd.top}%`,
    '--lm': `${pm.left}%`,
    '--tm': `${pm.top}%`,
    '--cd': `url(#capPiece-${i})`,
    '--cm': `url(#capPieceM-${i})`
  }
}
</script>

<template>
  <div class="landing-page">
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

        <!-- Mobile: simple card list -->
        <div class="flex flex-col gap-3 sm:hidden">
          <article
            v-for="feature in features"
            :key="feature.title"
            class="group relative overflow-hidden rounded-lg border border-white/[0.06] p-5"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <div class="flex items-start gap-4">
              <img
                :src="feature.icon"
                :alt="feature.title"
                class="w-5 h-5 invert opacity-40 mt-0.5 shrink-0"
              >
              <div>
                <span
                  class="inline-block text-[9px] font-bold tracking-widest uppercase text-white/50 bg-white/[0.06] border border-white/[0.1] rounded-full px-2.5 py-0.5 mb-2"
                  style="font-family: 'JetBrains Mono', monospace;"
                >{{ feature.tag }}</span>
                <h3
                  class="text-base font-bold text-white tracking-tight"
                  style="font-family: 'Bricolage Grotesque', sans-serif;"
                >
                  {{ feature.title }}
                </h3>
                <p class="text-[13px] text-white/40 leading-relaxed mt-1">
                  {{ feature.desc }}
                </p>
              </div>
            </div>
          </article>
        </div>

        <!-- Desktop: puzzle jigsaw -->
        <div
          class="cap-puzzle hidden sm:block"
          :style="{
            '--pz-ar-d': d.aspect,
            '--pz-ar-m': m.aspect,
            '--pz-wd': `${d.boxWidthPct}%`,
            '--pz-hd': `${d.boxHeightPct}%`,
            '--pz-wm': `${m.boxWidthPct}%`,
            '--pz-hm': `${m.boxHeightPct}%`
          }"
        >
          <svg
            class="cap-puzzle__defs"
            width="0"
            height="0"
            aria-hidden="true"
          >
            <defs>
              <clipPath
                v-for="(p, i) in d.pieces"
                :id="`capPiece-${i}`"
                :key="`d${i}`"
                clipPathUnits="objectBoundingBox"
              >
                <path :d="p.clip" />
              </clipPath>
              <clipPath
                v-for="(p, i) in m.pieces"
                :id="`capPieceM-${i}`"
                :key="`m${i}`"
                clipPathUnits="objectBoundingBox"
              >
                <path :d="p.clip" />
              </clipPath>
            </defs>
          </svg>

          <article
            v-for="(feature, i) in features"
            :key="feature.title"
            class="cap-piece group"
            :style="pieceStyle(i)"
          >
            <div class="cap-piece__inner">
              <img
                :src="feature.icon"
                :alt="feature.title"
                class="w-5 h-5 invert opacity-40 group-hover:opacity-60 transition-opacity mb-0.5"
              >
              <span class="cap-piece__tag">{{ feature.tag }}</span>
              <h3 class="cap-piece__title">
                {{ feature.title }}
              </h3>
              <p class="cap-piece__body">
                {{ feature.desc }}
              </p>
            </div>
          </article>

          <svg
            class="cap-puzzle__seams cap-puzzle__seams--d"
            :viewBox="d.viewBox"
            preserveAspectRatio="none"
            aria-hidden="true"
          >
            <path
              v-for="(p, i) in d.pieces"
              :key="i"
              :d="p.stroke"
            />
          </svg>
          <svg
            class="cap-puzzle__seams cap-puzzle__seams--m"
            :viewBox="m.viewBox"
            preserveAspectRatio="none"
            aria-hidden="true"
          >
            <path
              v-for="(p, i) in m.pieces"
              :key="i"
              :d="p.stroke"
            />
          </svg>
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
.cap-puzzle {
  position: relative;
  width: 100%;
  aspect-ratio: var(--pz-ar-d);
  margin-top: 8px;
}
.cap-puzzle__defs {
  position: absolute;
  width: 0;
  height: 0;
  pointer-events: none;
}
.cap-piece {
  position: absolute;
  width: var(--pz-wd);
  height: var(--pz-hd);
  left: var(--ld);
  top: var(--td);
  clip-path: var(--cd);
  -webkit-clip-path: var(--cd);
  z-index: 1;
  overflow: hidden;
  background:
    radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.06), transparent 58%),
    rgba(255,255,255,0.015);
  transition: background 0.3s ease;
}
.cap-piece::after {
  content: "";
  position: absolute;
  inset: 0;
  background: radial-gradient(90% 72% at 28% 18%, rgba(255,255,255,0.14), transparent 66%);
  opacity: 0;
  transition: opacity 0.3s ease;
  pointer-events: none;
}
.cap-piece:hover::after {
  opacity: 1;
}
.cap-piece:hover {
  background:
    radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.1), transparent 58%),
    rgba(255,255,255,0.03);
}
.cap-piece__inner {
  position: relative;
  z-index: 2;
  height: 100%;
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 12px;
  padding: 15% 15% 16%;
}
.cap-piece__tag {
  align-self: flex-start;
  max-width: 100%;
  overflow: hidden;
  white-space: nowrap;
  text-overflow: ellipsis;
  font-size: 10.5px;
  font-weight: 700;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: rgba(255,255,255,0.5);
  background: rgba(255,255,255,0.06);
  border: 1px solid rgba(255,255,255,0.1);
  border-radius: 999px;
  padding: 4px 12px;
  font-family: 'JetBrains Mono', monospace;
}
.cap-piece__title {
  font-size: clamp(1.15rem, 1.6vw, 1.45rem);
  font-weight: 700;
  letter-spacing: -0.02em;
  color: white;
  font-family: 'Bricolage Grotesque', sans-serif;
}
.cap-piece__body {
  font-size: 13.5px;
  font-weight: 450;
  line-height: 1.55;
  color: rgba(255,255,255,0.4);
}
.cap-puzzle__seams {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  z-index: 2;
  pointer-events: none;
  overflow: visible;
}
.cap-puzzle__seams path {
  fill: none;
  stroke: rgba(255,255,255,0.06);
  stroke-width: 1;
}
.cap-puzzle__seams--m {
  display: none;
}
</style>
