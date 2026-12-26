<script setup lang="ts">
interface Highlight {
  key: string
  img: string
  imgAlt: string
  title: string
  desc: string
}

const featured: Highlight = {
  key: 'treinamentos',
  img: '/home-treinamentos.png',
  imgAlt: 'Mentor orientando um aluno diante de um computador durante um treinamento de seguranca ofensiva',
  title: 'Treinamentos',
  desc: 'Trilhas guiadas que levam voce do zero ao pentest, com progressao clara, acompanhamento de evolucao e conteudo pratico em cada etapa.'
}

const secondary: Highlight[] = [
  {
    key: 'laboratorios',
    img: '/home-laboratorios.png',
    imgAlt: 'Mascote da Effront usando uma lupa para analisar um bug, representando laboratorios praticos',
    title: 'Laboratórios práticos',
    desc: 'Laboratórios e WebLabs direto no navegador para praticar vulnerabilidades reais em um ambiente controlado e seguro.'
  },
  {
    key: 'certificacoes',
    img: '/home-certificacoes.png',
    imgAlt: 'Mascote da Effront segurando um escudo com um badge dourado, representando certificacoes profissionais',
    title: 'Certificações profissionais',
    desc: 'Conquiste certificados e badges que comprovam suas habilidades, como a EWPT, e destaque seu conhecimento no mercado.'
  }
]
</script>

<template>
  <section
    id="conteudo"
    class="py-24 px-6"
  >
    <div class="max-w-6xl mx-auto">
      <!-- Cabecalho da secao -->
      <div class="flex flex-col gap-6 lg:flex-row lg:items-end lg:justify-between mb-12">
        <div class="max-w-2xl">
          <h2
            class="text-3xl sm:text-4xl font-extrabold text-white leading-[1.08]"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Como você aprende na Academy
          </h2>
          <p class="mt-5 text-white/40 text-lg leading-relaxed">
            Aprenda segurança ofensiva na prática, do zero à exploração de alvos reais, com trilhas guiadas, laboratórios no navegador e certificações que comprovam sua evolução.
          </p>
        </div>
        <NuxtLink
          to="/trilhas"
          class="hl-cta shrink-0 inline-flex items-center justify-center px-6 py-3 rounded-md text-sm font-semibold"
        >
          Explorar treinamentos
        </NuxtLink>
      </div>

      <!-- Grid: card destaque + 2 cards menores -->
      <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <!-- Card destaque (altura das duas linhas) -->
        <article class="hl-card hl-card--feature group lg:row-span-2 flex flex-col overflow-hidden">
          <div class="hl-card__media hl-card__media--feature">
            <img
              :src="featured.img"
              :alt="featured.imgAlt"
              width="800"
              height="600"
              loading="lazy"
              decoding="async"
              class="hl-card__img"
            >
          </div>
          <div class="p-7 sm:p-8">
            <h3
              class="text-2xl font-bold text-white tracking-tight"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.025em;"
            >
              {{ featured.title }}
            </h3>
            <p class="mt-3 text-white/45 leading-relaxed">
              {{ featured.desc }}
            </p>
          </div>
        </article>

        <!-- Cards menores -->
        <article
          v-for="card in secondary"
          :key="card.key"
          class="hl-card group flex flex-col sm:flex-row overflow-hidden"
        >
          <div class="hl-card__media hl-card__media--side shrink-0">
            <img
              :src="card.img"
              :alt="card.imgAlt"
              width="400"
              height="320"
              loading="lazy"
              decoding="async"
              class="hl-card__img"
            >
          </div>
          <div class="p-6 sm:p-7 flex flex-col justify-center">
            <h3
              class="text-xl font-bold text-white tracking-tight"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.025em;"
            >
              {{ card.title }}
            </h3>
            <p class="mt-2.5 text-sm text-white/45 leading-relaxed">
              {{ card.desc }}
            </p>
          </div>
        </article>
      </div>
    </div>
  </section>
</template>

<style scoped>
.hl-cta {
  background: var(--ef-gold);
  color: #0a0e1a;
  transition: transform 0.22s ease, background-color 0.22s ease, box-shadow 0.22s ease;
}
.hl-cta:hover {
  background: #d8ad52;
  transform: translateY(-2px);
  box-shadow: 0 10px 30px rgba(200, 155, 60, 0.3);
}
.hl-cta:focus-visible {
  outline: 2px solid var(--ef-gold);
  outline-offset: 3px;
}

.hl-card {
  position: relative;
  border: 1px solid rgba(255, 255, 255, 0.06);
  border-radius: 14px;
  background:
    radial-gradient(120% 85% at 12% 0%, rgba(255, 255, 255, 0.04), transparent 58%),
    rgba(255, 255, 255, 0.015);
  transition: border-color 0.3s ease, background 0.3s ease, box-shadow 0.3s ease, transform 0.3s ease;
}
.hl-card:hover {
  border-color: rgba(200, 155, 60, 0.28);
  box-shadow: 0 14px 40px rgba(0, 0, 0, 0.4);
  transform: translateY(-3px);
}

.hl-card__media {
  position: relative;
  overflow: hidden;
  background: linear-gradient(180deg, var(--ef-hero-petrol), var(--ef-hero-bg));
}
.hl-card__media--feature {
  aspect-ratio: 16 / 10;
}
.hl-card__media--side {
  width: 100%;
  aspect-ratio: 16 / 9;
}
@media (min-width: 640px) {
  .hl-card__media--side {
    width: 11rem;
    aspect-ratio: auto;
  }
}

.hl-card__img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}
.hl-card:hover .hl-card__img {
  transform: scale(1.04);
}

@media (prefers-reduced-motion: reduce) {
  .hl-cta:hover,
  .hl-card:hover {
    transform: none;
  }
  .hl-card:hover .hl-card__img {
    transform: none;
  }
}
</style>
