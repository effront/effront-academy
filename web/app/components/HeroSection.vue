<script setup lang="ts">
interface Pillar {
  icon: string
  label: string
}

const pillars: Pillar[] = [
  { icon: 'i-lucide-flask-conical', label: 'Laboratórios práticos' },
  { icon: 'i-lucide-crosshair', label: 'Segurança ofensiva' },
  { icon: 'i-lucide-award', label: 'Certificações profissionais' }
]

// Asset publico (public/BugCatchers.png) servido na raiz em runtime. Binding
// dinamico para o Vite nao tentar resolver o caminho como import no build.
const mascotSrc = '/BugCatchers.png'

// Posições fixas e deterministicas para evitar divergencia de hidratacao no SSR.
interface Particle {
  id: number
  left: string
  top: string
  delay: string
  duration: string
  size: string
}

const particles: Particle[] = [
  { id: 1, left: '8%', top: '22%', delay: '0s', duration: '7s', size: '3px' },
  { id: 2, left: '18%', top: '68%', delay: '1.4s', duration: '9s', size: '2px' },
  { id: 3, left: '30%', top: '14%', delay: '2.1s', duration: '8s', size: '2px' },
  { id: 4, left: '42%', top: '80%', delay: '0.8s', duration: '10s', size: '3px' },
  { id: 5, left: '55%', top: '30%', delay: '3.2s', duration: '7.5s', size: '2px' },
  { id: 6, left: '63%', top: '58%', delay: '1.9s', duration: '9.5s', size: '3px' },
  { id: 7, left: '72%', top: '20%', delay: '2.6s', duration: '8.5s', size: '2px' },
  { id: 8, left: '80%', top: '72%', delay: '0.4s', duration: '11s', size: '3px' },
  { id: 9, left: '88%', top: '40%', delay: '3.8s', duration: '7s', size: '2px' },
  { id: 10, left: '14%', top: '46%', delay: '2.3s', duration: '10.5s', size: '2px' },
  { id: 11, left: '48%', top: '52%', delay: '4.1s', duration: '8s', size: '2px' },
  { id: 12, left: '67%', top: '86%', delay: '1.1s', duration: '9s', size: '3px' }
]

function particleStyle(p: Particle) {
  return {
    left: p.left,
    top: p.top,
    width: p.size,
    height: p.size,
    animationDelay: p.delay,
    animationDuration: p.duration
  }
}
</script>

<template>
  <section
    class="hero"
    aria-label="Formação em segurança ofensiva"
  >
    <!-- Camadas de fundo (decorativas) -->
    <div
      class="hero__bg"
      aria-hidden="true"
    >
      <div class="hero__grain" />
      <div class="hero__beam" />
      <div class="hero__source" />
      <div class="hero__particles">
        <span
          v-for="p in particles"
          :key="p.id"
          class="hero__particle"
          :style="particleStyle(p)"
        />
      </div>
    </div>

    <div class="hero__inner">
      <div class="hero__content">
        <p class="hero__eyebrow">
          Formação em Segurança Ofensiva
        </p>

        <h1 class="hero__title">
          Aprenda a pensar como um
          <span class="hero__accent">atacante</span>.
          Torne-se um especialista em
          <span class="hero__accent">segurança</span>.
        </h1>

        <div class="hero__actions">
          <NuxtLink
            to="/trilhas"
            class="hero__btn hero__btn--primary"
          >
            Explorar treinamentos
          </NuxtLink>
          <a
            href="#conteudo"
            class="hero__btn hero__btn--ghost"
          >
            Conhecer a Academy
          </a>
        </div>

        <ul class="hero__pillars">
          <li
            v-for="pillar in pillars"
            :key="pillar.label"
            class="hero__pillar"
          >
            <UIcon
              :name="pillar.icon"
              class="hero__pillar-icon"
            />
            <span>{{ pillar.label }}</span>
          </li>
        </ul>
      </div>

      <div class="hero__visual">
        <img
          :src="mascotSrc"
          alt="Cyber Bug Hunter, mascote da Effront Academy, personagem com chapeu verde-petroleo e oculos de protecao segurando um escaravelho dourado brilhante e uma rede de captura"
          class="hero__mascot"
          width="640"
          height="760"
          fetchpriority="high"
          decoding="async"
        >
      </div>
    </div>

    <!-- Transicao organica para a proxima secao -->
    <div
      class="hero__fade"
      aria-hidden="true"
    />
  </section>
</template>

<style scoped>
.hero {
  position: relative;
  overflow: hidden;
  isolation: isolate;
  background:
    radial-gradient(120% 90% at 80% 12%, rgba(12, 34, 63, 0.75) 0%, transparent 60%),
    linear-gradient(180deg, var(--ef-hero-bg) 0%, var(--ef-hero-petrol) 45%, var(--ef-hero-bg) 100%);
}

.hero__bg {
  position: absolute;
  inset: 0;
  z-index: 0;
  pointer-events: none;
}

/* Textura granulada sutil */
.hero__grain {
  position: absolute;
  inset: 0;
  opacity: 0.045;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 256 256' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)'/%3E%3C/svg%3E");
  background-size: 160px 160px;
}

/* Feixe dourado diagonal, estilo scanner, emanando do equipamento do mascote */
.hero__beam {
  position: absolute;
  inset: -20% -10%;
  background: conic-gradient(
    from 208deg at 82% 16%,
    transparent 0deg,
    rgba(200, 155, 60, 0.02) 6deg,
    rgba(200, 155, 60, 0.16) 13deg,
    rgba(255, 220, 150, 0.22) 17deg,
    rgba(200, 155, 60, 0.14) 21deg,
    rgba(200, 155, 60, 0.02) 28deg,
    transparent 34deg
  );
  filter: blur(34px);
  mix-blend-mode: screen;
  transform-origin: 82% 16%;
  animation: beam-pulse 7s ease-in-out infinite;
}

/* Brilho na origem do feixe (mao/escaravelho do mascote) */
.hero__source {
  position: absolute;
  top: 10%;
  right: 14%;
  width: 22rem;
  height: 22rem;
  background: radial-gradient(circle, rgba(255, 215, 140, 0.28) 0%, rgba(200, 155, 60, 0.1) 32%, transparent 68%);
  filter: blur(26px);
  mix-blend-mode: screen;
  animation: source-pulse 7s ease-in-out infinite;
}

.hero__particles {
  position: absolute;
  inset: 0;
}
.hero__particle {
  position: absolute;
  border-radius: 999px;
  background: rgba(200, 155, 60, 0.6);
  box-shadow: 0 0 6px rgba(200, 155, 60, 0.5);
  opacity: 0;
  animation-name: particle-drift;
  animation-timing-function: ease-in-out;
  animation-iteration-count: infinite;
}

.hero__inner {
  position: relative;
  z-index: 1;
  max-width: 72rem;
  margin: 0 auto;
  padding: 7rem 1.5rem 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2rem;
}

.hero__content {
  width: 100%;
  max-width: 42rem;
  text-align: center;
}

.hero__eyebrow {
  font-family: var(--font-mono);
  font-size: 0.72rem;
  font-weight: 500;
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--ef-gold);
  margin: 0 0 1.25rem;
  opacity: 0;
  animation: fade-up 0.7s ease 0.05s forwards;
}

.hero__title {
  font-family: var(--font-display);
  font-weight: 800;
  font-size: clamp(2.1rem, 5.2vw, 3.65rem);
  line-height: 1.06;
  letter-spacing: -0.03em;
  color: var(--ef-text-primary);
  margin: 0;
  text-wrap: balance;
  opacity: 0;
  animation: fade-up 0.7s ease 0.15s forwards;
}
.hero__accent {
  color: var(--ef-gold);
}

.hero__actions {
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 0.9rem;
  margin-top: 2.25rem;
  opacity: 0;
  animation: fade-up 0.7s ease 0.25s forwards;
}

.hero__btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.85rem 1.6rem;
  border-radius: var(--radius);
  font-size: 0.95rem;
  font-weight: 600;
  text-decoration: none;
  transition: transform 0.22s ease, background-color 0.22s ease, border-color 0.22s ease, box-shadow 0.22s ease, color 0.22s ease;
}
.hero__btn:focus-visible {
  outline: 2px solid var(--ef-gold);
  outline-offset: 3px;
}
.hero__btn--primary {
  background: var(--ef-gold);
  color: #0a0e1a;
  box-shadow: 0 6px 24px rgba(200, 155, 60, 0.28);
}
.hero__btn--primary:hover {
  background: #d8ad52;
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(200, 155, 60, 0.4);
}
.hero__btn--ghost {
  background: rgba(255, 255, 255, 0.04);
  color: var(--ef-text-primary);
  border: 1px solid rgba(255, 255, 255, 0.16);
}
.hero__btn--ghost:hover {
  background: rgba(255, 255, 255, 0.08);
  border-color: rgba(200, 155, 60, 0.5);
  transform: translateY(-2px);
}

.hero__pillars {
  list-style: none;
  margin: 2.5rem 0 0;
  padding: 0;
  display: flex;
  flex-wrap: wrap;
  justify-content: center;
  gap: 0.75rem 1.75rem;
  opacity: 0;
  animation: fade-up 0.7s ease 0.35s forwards;
}
.hero__pillar {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  font-size: 0.85rem;
  font-weight: 500;
  color: var(--ef-text-secondary);
}
.hero__pillar-icon {
  width: 1.05rem;
  height: 1.05rem;
  color: var(--ef-gold);
  flex-shrink: 0;
}

.hero__visual {
  width: 100%;
  display: flex;
  justify-content: center;
  align-items: flex-end;
}
.hero__mascot {
  width: auto;
  height: auto;
  max-width: 20rem;
  max-height: 34rem;
  object-fit: contain;
  filter: drop-shadow(0 24px 48px rgba(0, 0, 0, 0.55));
  animation: mascot-breathe 6s ease-in-out infinite;
}

/* Transicao suave para a proxima secao (fade para o preto da pagina) */
.hero__fade {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  height: 10rem;
  z-index: 1;
  pointer-events: none;
  background: linear-gradient(180deg, transparent 0%, var(--color-bg) 92%);
}

/* Desktop: layout assimetrico, mascote ancorado a base a direita */
@media (min-width: 1024px) {
  .hero__inner {
    flex-direction: row;
    align-items: flex-end;
    justify-content: space-between;
    gap: 2rem;
    padding: 8.5rem 1.5rem 0;
    min-height: 90vh;
  }
  .hero__content {
    text-align: left;
    max-width: 36rem;
    padding-bottom: 7rem;
    flex: 1 1 auto;
  }
  .hero__actions,
  .hero__pillars {
    justify-content: flex-start;
  }
  .hero__visual {
    flex: 0 0 auto;
    width: auto;
    align-self: flex-end;
  }
  .hero__mascot {
    max-width: 30rem;
    max-height: 42rem;
  }
}

@keyframes fade-up {
  from { opacity: 0; transform: translateY(18px); }
  to { opacity: 1; transform: translateY(0); }
}
@keyframes beam-pulse {
  0%, 100% { opacity: 0.7; }
  50% { opacity: 1; }
}
@keyframes source-pulse {
  0%, 100% { opacity: 0.65; transform: scale(1); }
  50% { opacity: 1; transform: scale(1.08); }
}
@keyframes mascot-breathe {
  0%, 100% { transform: translateY(0) scale(1); }
  50% { transform: translateY(-6px) scale(1.012); }
}
@keyframes particle-drift {
  0% { opacity: 0; transform: translateY(8px); }
  25% { opacity: 0.8; }
  50% { opacity: 0.35; transform: translateY(-10px); }
  75% { opacity: 0.7; }
  100% { opacity: 0; transform: translateY(-22px); }
}

@media (prefers-reduced-motion: reduce) {
  .hero__eyebrow,
  .hero__title,
  .hero__actions,
  .hero__pillars {
    opacity: 1;
    animation: none;
  }
  .hero__beam,
  .hero__source,
  .hero__mascot,
  .hero__particle {
    animation: none;
  }
  .hero__particle {
    opacity: 0.4;
  }
  .hero__btn:hover {
    transform: none;
  }
}
</style>
