<script setup lang="ts">
import { CAP_PUZZLE, CAP_PUZZLE_MOBILE } from '~/data/capPuzzle'

const features = [
  { icon: '/icons/terminal.svg', title: 'Conteúdo prático', desc: 'Laboratório em cada aula com comandos reais, ferramentas reais e verificação de execução.' },
  { icon: '/icons/radar.svg', title: 'Do zero ao pentest', desc: 'Trilhas estruturadas que levam de fundamentos de redes até red team e bug bounty.' },
  { icon: '/icons/shield-check.svg', title: 'Fonte verificada', desc: 'Baseado em experiência prática, fontes primárias (RFCs, NIST, OWASP, MITRE) e conteúdo validado pela comunidade.' },
  { icon: '/icons/graduation-cap.svg', title: 'Certificados', desc: 'Comprove seu conhecimento ao completar cada trilha com certificado verificável.' },
  { icon: '/icons/target.svg', title: 'Aprenda fazendo', desc: 'Cada módulo tem desafios práticos que simulam cenários reais de segurança ofensiva.' },
  { icon: '/icons/flag.svg', title: 'Seu ritmo', desc: 'Avance no seu tempo com checkpoints claros e acompanhamento de progresso em cada trilha.' }
]

const foundations = [
  { img: '/illustrations/SO.webp', title: 'Sistemas operacionais', desc: 'Domine Linux e Windows na linha de comando.' },
  { img: '/illustrations/redes.webp', title: 'Redes', desc: 'Entenda como sistemas se comunicam.' },
  { img: '/illustrations/web.webp', title: 'Aplicações web', desc: 'Explore como a web funciona por dentro.' }
]

const roadmap = [
  {
    num: '01',
    title: 'Construa sua base',
    desc: 'Comece com os fundamentos por trás de toda carreira em cibersegurança, entenda redes, sistemas operacionais e como aplicações web funcionam, sem pré-requisitos.',
    img: '/illustrations/sophistication.svg'
  },
  {
    num: '02',
    title: 'Aprofunde em uma técnica',
    desc: 'Estude tópicos individuais ou siga uma trilha por áreas como escalação de privilégios, Active Directory e análise de tráfego de rede.',
    img: '/illustrations/penetration.svg'
  },
  {
    num: '03',
    title: 'Prepare-se para o mercado',
    desc: 'Trabalhe nos conhecimentos e técnicas que uma vaga exige, siga trilhas de pentesting, red team ou outra especialização com exercícios práticos ao longo do caminho.',
    img: '/illustrations/red-team.svg'
  }
]

const whyCards = [
  { icon: '/icons/crosshair.svg', title: 'Entenda os detalhes', desc: 'Estude como sistemas funcionam, onde vulnerabilidades aparecem e como técnicas as exploram ou detectam, construa o conhecimento por trás das suas decisões.' },
  { icon: '/icons/terminal.svg', title: 'Faça você mesmo', desc: 'Use o que aprendeu contra alvos hospedados, complete exercícios práticos e enfrente avaliações que testam seu entendimento com simulações reais.' },
  { icon: '/icons/key.svg', title: 'Ferramentas reais, setup mínimo', desc: 'Lance seu lab no navegador com todas as ferramentas necessárias para os exercícios, ou conecte seu próprio ambiente via VPN.' },
  { icon: '/icons/graduation-cap.svg', title: 'Comprove suas habilidades', desc: 'Enfrente desafios que espelham engajamentos reais, complete objetivos técnicos e documente suas descobertas e recomendações.' }
]

const proofStats = [
  { value: '12k+', label: 'Hackers em formação' },
  { value: '55', label: 'Laboratórios práticos' },
  { value: '127', label: 'Aulas com execução verificada' },
  { value: '98%', label: 'Recomendam a plataforma' }
]

const testimonials = [
  {
    name: 'Rafael Nunes',
    role: 'Analista de segurança ofensiva',
    text: 'Saí da teoria e fui direto para a prática, os labs sobem em segundos e cada aula tem um alvo real para explorar, foi o que me fez fechar minha primeira vaga de pentest.'
  },
  {
    name: 'Camila Figueiredo',
    role: 'Estudante de engenharia de computação',
    text: 'A trilha de fundamentos me deu a base que faltava, consegui entender redes e Linux de verdade antes de partir para web, o acompanhamento de progresso me manteve constante.'
  },
  {
    name: 'Diego Albuquerque',
    role: 'Analista SOC em transição para red team',
    text: 'O que mais gosto é a verificação de execução, não dá para avançar sem realmente ter feito, isso mudou a forma como estudo segurança.'
  }
]

const faqs = [
  {
    label: 'Preciso montar meu próprio ambiente?',
    content: 'Não, cada laboratório sobe um container isolado direto no navegador com todas as ferramentas prontas, você também pode conectar seu próprio ambiente via VPN WireGuard se preferir, mas nada é obrigatório para começar.'
  },
  {
    label: 'Os alvos são reais ou simulados?',
    content: 'Os alvos são máquinas e aplicações reais e vulneráveis rodando em containers dedicados, você explora as mesmas falhas que encontraria em um engajamento de verdade, apenas em um ambiente controlado e seguro.'
  },
  {
    label: 'Tem opção gratuita?',
    content: 'Sim, a trilha de fundamentos e uma seleção de laboratórios introdutórios são gratuitos, você constrói sua base e só avança para os treinamentos especializados quando quiser.'
  },
  {
    label: 'Qual a diferença entre aulas, labs e trilhas?',
    content: 'As aulas trazem a explicação técnica com um exercício prático acoplado, os labs são ambientes completos para você atacar máquinas vulneráveis do início ao fim, e as trilhas são sequências guiadas que combinam aulas e labs para levar você de um nível ao próximo de forma estruturada.'
  },
  {
    label: 'Como funcionam XP e flags?',
    content: 'Cada aula concluída e cada flag capturada em um laboratório concedem XP, o XP alimenta seu rank nomeado e sua posição no ranking, as flags comprovam que você realmente resolveu o desafio, não basta ler, é preciso executar.'
  }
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
    <!-- ==================== HERO ==================== -->
    <HeroSection />

    <!-- ==================== HIGHLIGHTS ==================== -->
    <HomeHighlights />

    <!-- ==================== FOUNDATIONS ==================== -->
    <section class="py-24 px-6 border-t border-white/[0.08]">
      <div class="max-w-6xl mx-auto flex flex-col lg:flex-row items-center gap-12 lg:gap-16">
        <div class="flex-[1.15] min-w-0">
          <div
            class="text-xs font-bold tracking-widest uppercase text-white/50 mb-6"
            style="font-family: 'JetBrains Mono', monospace; letter-spacing: 0.08em;"
          >
            Para iniciantes
          </div>
          <h2
            class="text-3xl sm:text-4xl lg:text-5xl font-extrabold text-white leading-[1.08]"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Sua jornada começa
            <span class="text-white/50">do zero</span>
          </h2>
          <p class="mt-6 text-white/40 text-lg leading-relaxed">
            Comece com a trilha de Fundamentos de Segurança da Informação, aprenda os conceitos de sistemas operacionais e redes que você vai usar ao longo de toda a carreira.
          </p>
          <p class="mt-6 text-white/35 text-sm leading-relaxed">
            A trilha de fundamentos é gratuita, construa sua base antes de avançar para treinamentos especializados.
          </p>
        </div>

        <div class="flex-1 min-w-0 w-full flex flex-col gap-4">
          <div
            v-for="f in foundations"
            :key="f.title"
            class="flex items-center gap-5 p-6 rounded-xl"
          >
            <div class="w-36 h-36 shrink-0 flex items-center justify-center">
              <img
                :src="f.img"
                :alt="f.title"
                class="w-36 h-36 object-contain"
              >
            </div>
            <div class="flex-1 min-w-0">
              <h3
                class="text-lg font-bold text-white tracking-tight"
                style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.02em;"
              >
                {{ f.title }}
              </h3>
              <p class="mt-1.5 text-sm text-white/40 leading-relaxed">
                {{ f.desc }}
              </p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== ROADMAP ==================== -->
    <section class="py-24 px-6 border-t border-white/[0.08]">
      <div class="max-w-6xl mx-auto">
        <h2
          class="text-3xl sm:text-4xl font-extrabold text-white tracking-tight leading-tight mb-12"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          O que você quer aprender?
        </h2>

        <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div
            v-for="r in roadmap"
            :key="r.num"
            class="group flex flex-col rounded-xl border border-white/[0.06] overflow-hidden hover:border-white/[0.12] transition-colors"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <div class="p-6 sm:p-7 flex-1">
              <span
                class="text-xs font-bold text-white/30 tracking-widest uppercase"
                style="font-family: 'JetBrains Mono', monospace;"
              >{{ r.num }}</span>
              <h3
                class="mt-4 text-xl font-bold text-white tracking-tight"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ r.title }}
              </h3>
              <p class="mt-3 text-sm text-white/40 leading-relaxed">
                {{ r.desc }}
              </p>
            </div>
            <div class="px-6 pb-6 flex justify-center">
              <img
                :src="r.img"
                :alt="r.title"
                class="w-full max-w-[180px] h-auto opacity-50 group-hover:opacity-70 transition-opacity"
              >
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== WHY ==================== -->
    <section class="py-24 px-6 border-t border-white/[0.08]">
      <div class="max-w-6xl mx-auto">
        <div class="max-w-3xl mb-12">
          <h2
            class="text-3xl sm:text-4xl lg:text-5xl font-extrabold text-white leading-[1.08]"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Feita para te preparar
            <span class="text-white/50">para o mercado</span>
          </h2>
          <p class="mt-6 text-white/40 text-lg leading-relaxed">
            Executar um comando é um passo, entender a saída e decidir o que fazer em seguida exige conhecimento mais profundo, a Academy conecta explicações técnicas detalhadas com exercícios práticos para que você vá além da teoria.
          </p>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div
            v-for="w in whyCards"
            :key="w.title"
            class="flex flex-col items-start rounded-xl p-7 sm:p-8"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <h3
              class="text-xl font-bold text-white tracking-tight"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.025em;"
            >
              {{ w.title }}
            </h3>
            <p class="mt-3 text-white/40 leading-relaxed">
              {{ w.desc }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== FEATURES (puzzle grid) ==================== -->
    <section class="py-24 px-6 relative border-t border-white/[0.08]">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_at_center,rgba(255,255,255,0.015)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-6xl mx-auto">
        <div class="mb-12 max-w-2xl">
          <h2
            class="text-3xl sm:text-4xl font-extrabold tracking-tight text-white leading-tight"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Por que a Effront
          </h2>
          <p class="mt-5 text-white/40 text-lg leading-relaxed">
            Prepare-se para o mercado de cibersegurança com treinamento interativo, guiado e prático, aprenda as habilidades necessárias para se destacar.
          </p>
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

    <!-- ==================== PROVA SOCIAL ==================== -->
    <section class="py-24 px-6 border-t border-white/[0.08]">
      <div class="max-w-6xl mx-auto">
        <div class="max-w-2xl mb-12">
          <div
            class="text-xs font-bold tracking-widest uppercase text-white/50 mb-4"
            style="font-family: 'JetBrains Mono', monospace; letter-spacing: 0.08em;"
          >
            Comunidade
          </div>
          <h2
            class="text-3xl sm:text-4xl font-extrabold text-white leading-[1.08]"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Mais de 12 mil hackers
            <span class="text-white/50">treinam na Effront</span>
          </h2>
          <p class="mt-5 text-white/40 text-lg leading-relaxed">
            De quem está começando do zero a profissionais em transição para red team, todos praticam com labs reais e evoluem no seu ritmo.
          </p>
        </div>

        <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <div
            v-for="stat in proofStats"
            :key="stat.label"
            class="rounded-xl border border-white/[0.06] p-6"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <p
              class="text-3xl sm:text-4xl font-extrabold text-white tabular-nums"
              style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
            >
              {{ stat.value }}
            </p>
            <p class="mt-2 text-xs text-white/40 leading-relaxed">
              {{ stat.label }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== DEPOIMENTOS ==================== -->
    <section class="py-24 px-6 border-t border-white/[0.08]">
      <div class="max-w-6xl mx-auto">
        <h2
          class="text-3xl sm:text-4xl font-extrabold text-white tracking-tight leading-tight mb-12"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Quem já está na jornada
        </h2>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <UCard
            v-for="t in testimonials"
            :key="t.name"
            class="bg-white/[0.015] border border-white/[0.06]"
          >
            <UIcon
              name="i-lucide-quote"
              class="w-6 h-6 text-white/15 mb-4"
            />
            <p class="text-sm text-white/55 leading-relaxed mb-6">
              {{ t.text }}
            </p>
            <div class="flex items-center gap-3">
              <div class="w-9 h-9 rounded-full bg-white/[0.06] border border-white/[0.08] flex items-center justify-center shrink-0">
                <span class="text-xs font-bold text-white/50">{{ t.name[0] }}</span>
              </div>
              <div>
                <p class="text-sm font-bold text-white tracking-tight">
                  {{ t.name }}
                </p>
                <p class="text-xs text-white/35">
                  {{ t.role }}
                </p>
              </div>
            </div>
          </UCard>
        </div>
      </div>
    </section>

    <!-- ==================== FAQ ==================== -->
    <section class="py-24 px-6 border-t border-white/[0.08]">
      <div class="max-w-3xl mx-auto">
        <h2
          class="text-3xl sm:text-4xl font-extrabold text-white tracking-tight leading-tight mb-4"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Perguntas frequentes
        </h2>
        <p class="text-white/40 text-lg leading-relaxed mb-10">
          O que você precisa saber antes de começar.
        </p>

        <UAccordion
          :items="faqs"
          :ui="{ item: 'border-b border-white/[0.06]' }"
        >
          <template #body="{ item }">
            <p class="text-sm text-white/45 leading-relaxed pb-4">
              {{ item.content }}
            </p>
          </template>
        </UAccordion>
      </div>
    </section>

    <!-- ==================== FINAL CTA ==================== -->
    <section
      class="py-24 sm:py-32 px-6 border-t border-white/[0.08] text-center relative"
      style="background: radial-gradient(ellipse 80% 65% at 50% 100%, rgba(255,255,255,0.03) 0%, transparent 70%);"
    >
      <div class="max-w-2xl mx-auto">
        <h2
          class="text-3xl sm:text-4xl lg:text-5xl font-extrabold text-white leading-[1.08]"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Comece hoje, grátis
        </h2>
        <p class="mt-5 text-white/40 text-lg leading-relaxed">
          Crie sua conta e comece a aprender cibersegurança com conteúdo prático, trilhas guiadas e laboratórios reais.
        </p>
        <div class="mt-8">
          <NuxtLink
            to="/register"
            class="inline-flex items-center justify-center px-6 py-3 bg-white text-black text-sm font-semibold rounded-md hover:bg-white/90 transition-colors"
          >
            Criar conta grátis
          </NuxtLink>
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
