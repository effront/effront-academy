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

      <!-- Grid: card destaque (3 col x 2 linhas) + 2 cards menores (2 col) -->
      <div class="grid gap-5 lg:grid-cols-5 mt-10 lg:mt-12">
        <!-- Card destaque: imagem embaixo, texto acima -->
        <article class="hl-feature group lg:col-span-3 lg:row-span-2 flex flex-col overflow-hidden">
          <div class="p-8 sm:p-10">
            <h3
              class="text-2xl sm:text-3xl font-bold text-white tracking-tight"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.025em;"
            >
              {{ featured.title }}
            </h3>
            <p class="mt-4 text-white/70 text-lg leading-relaxed max-w-xl">
              {{ featured.desc }}
            </p>
          </div>
          <img
            :src="featured.img"
            :alt="featured.imgAlt"
            width="800"
            height="600"
            loading="lazy"
            decoding="async"
            class="hl-feature__img order-last mt-8 w-full sm:w-auto sm:max-w-[92%] sm:max-h-[22rem] self-center object-contain"
          >
        </article>

        <!-- Cards menores: imagem pequena a esquerda, texto a direita -->
        <article
          v-for="card in secondary"
          :key="card.key"
          class="hl-card group lg:col-span-2 grid grid-cols-[6.5rem_1fr] sm:grid-cols-[9rem_1fr] items-center gap-5 overflow-hidden p-5 sm:p-6"
        >
          <div class="hl-card__media">
            <img
              :src="card.img"
              :alt="card.imgAlt"
              width="400"
              height="400"
              loading="lazy"
              decoding="async"
              class="hl-card__img"
            >
          </div>
          <div>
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

/* Card destaque: fundo colorido Effront (petrol -> gold), dourado protagonista */
.hl-feature {
  position: relative;
  border: 1px solid rgba(200, 155, 60, 0.3);
  border-radius: 14px;
  background:
    radial-gradient(130% 110% at 85% 115%, rgba(200, 155, 60, 0.5) 0%, transparent 55%),
    linear-gradient(150deg, var(--ef-hero-petrol) 0%, #0a1526 55%, var(--ef-hero-bg) 100%);
  transition: border-color 0.3s ease, box-shadow 0.3s ease, transform 0.3s ease;
}
.hl-feature:hover {
  border-color: rgba(200, 155, 60, 0.55);
  box-shadow: 0 18px 50px rgba(0, 0, 0, 0.45);
  transform: translateY(-3px);
}
.hl-feature__img {
  height: auto;
  filter: drop-shadow(0 18px 36px rgba(0, 0, 0, 0.5));
  transition: transform 0.4s ease;
}
.hl-feature:hover .hl-feature__img {
  transform: scale(1.03);
}

/* Cards menores: superficie escura */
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
  border-radius: 10px;
  aspect-ratio: 1 / 1;
  background: linear-gradient(180deg, var(--ef-hero-petrol), var(--ef-hero-bg));
}
.hl-card__img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.4s ease;
}
.hl-card:hover .hl-card__img {
  transform: scale(1.05);
}

@media (prefers-reduced-motion: reduce) {
  .hl-cta:hover,
  .hl-card:hover,
  .hl-feature:hover {
    transform: none;
  }
  .hl-card:hover .hl-card__img,
  .hl-feature:hover .hl-feature__img {
    transform: none;
  }
}
</style>
