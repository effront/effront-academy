<script setup lang="ts">
useHead({ title: 'EWPT - Effront Web Penetration Tester' })

const modules = [
  { title: 'Reconhecimento e enumeração web', difficulty: 'Fácil', topics: ['Subdomain enum', 'Directory bruteforce', 'Tech fingerprinting', 'Google dorking'] },
  { title: 'Vulnerabilidades de injeção', difficulty: 'Médio', topics: ['SQL Injection', 'NoSQL Injection', 'Command Injection', 'SSTI'] },
  { title: 'Cross-Site Scripting (XSS)', difficulty: 'Médio', topics: ['Reflected XSS', 'Stored XSS', 'DOM XSS', 'CSP bypass'] },
  { title: 'Autenticação e controle de acesso', difficulty: 'Médio', topics: ['Auth bypass', 'IDOR', 'Privilege escalation', 'JWT attacks'] },
  { title: 'Falhas de lógica e upload', difficulty: 'Médio', topics: ['Business logic flaws', 'File upload bypass', 'Race conditions', 'SSRF'] },
  { title: 'Exploração avançada', difficulty: 'Difícil', topics: ['Deserialization', 'XXE', 'Prototype pollution', 'WebSocket attacks'] },
  { title: 'Pós-exploração e relatório', difficulty: 'Difícil', topics: ['Pivoting', 'Data exfiltration', 'Report writing', 'CVSS scoring'] }
]

const examDetails = [
  { label: 'Duração do lab', value: '7 dias' },
  { label: 'Prazo do relatório', value: '7 dias após o lab' },
  { label: 'Tentativas por voucher', value: '2' },
  { label: 'Retake', value: 'Após 14 dias' },
  { label: 'Resultado', value: 'Até 20 dias úteis' },
  { label: 'Validade', value: 'Sem expiração' }
]

const steps = [
  { num: '01', title: 'Complete a trilha', desc: 'Termine todos os módulos da trilha Web Penetration Testing com aprovação nos quizzes e labs.' },
  { num: '02', title: 'Adquira o voucher', desc: 'Com a trilha completa, adquira o voucher de exame na página de certificações.' },
  { num: '03', title: 'Realize o pentest', desc: 'Acesse o ambiente de exame via VPN, identifique e explore vulnerabilidades em aplicações web reais.' },
  { num: '04', title: 'Envie o relatório', desc: 'Documente todas as descobertas em um relatório profissional com evidências, impacto e remediação.' },
  { num: '05', title: 'Receba o certificado', desc: 'Após avaliação, receba seu certificado digital EWPT verificável e o badge para seu perfil.' }
]

const faq = [
  { q: 'Preciso terminar a trilha antes de fazer o exame?', a: 'Sim, é necessário completar todos os módulos da trilha Web Penetration Testing com aprovação antes de poder agendar o exame.' },
  { q: 'Como funciona o ambiente de exame?', a: 'Você recebe acesso VPN a um ambiente com aplicações web reais contendo vulnerabilidades, semelhante a um engajamento profissional de pentest.' },
  { q: 'O que o relatório deve conter?', a: 'Um relatório profissional com sumário executivo, metodologia, cada vulnerabilidade encontrada com evidências (screenshots, payloads), classificação de severidade (CVSS), impacto e recomendações de remediação.' },
  { q: 'O certificado expira?', a: 'Não, o certificado EWPT não possui data de expiração.' },
  { q: 'Posso usar minhas próprias ferramentas?', a: 'Sim, você pode conectar seu ambiente via VPN e usar qualquer ferramenta, ou utilizar o lab no navegador com ferramentas pré-instaladas.' },
  { q: 'O que acontece se eu reprovar?', a: 'Cada voucher dá direito a 2 tentativas, a segunda tentativa pode ser iniciada após 14 dias da primeira.' }
]

const openFaq = ref<number | null>(null)

function toggleFaq(i: number) {
  openFaq.value = openFaq.value === i ? null : i
}

function difficultyColor(d: string) {
  if (d === 'Fácil') return 'text-emerald-400 bg-emerald-400/10 border-emerald-400/20'
  if (d === 'Difícil') return 'text-red-400 bg-red-400/10 border-red-400/20'
  return 'text-amber-400 bg-amber-400/10 border-amber-400/20'
}
</script>

<template>
  <div class="cert-page">
    <!-- ==================== HERO ==================== -->
    <section class="pt-16 pb-20 px-6 relative overflow-hidden">
      <div class="absolute inset-0 bg-[radial-gradient(ellipse_60%_50%_at_50%_0%,rgba(255,255,255,0.03)_0%,transparent_70%)] pointer-events-none" />
      <div class="relative max-w-5xl mx-auto flex flex-col lg:flex-row items-center gap-10 lg:gap-16">
        <div class="flex-1 min-w-0">
          <div
            class="text-xs font-bold tracking-widest uppercase text-white/50 mb-4"
            style="font-family: 'JetBrains Mono', monospace; letter-spacing: 0.08em;"
          >
            Certificação oficial
          </div>
          <h1
            class="text-3xl sm:text-4xl lg:text-5xl font-extrabold tracking-tight text-white leading-[1.08]"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            Effront Web Penetration Tester
          </h1>
          <p class="mt-5 text-white/40 text-lg leading-relaxed">
            Prove que você consegue identificar, explorar e documentar vulnerabilidades em aplicações web reais, com um exame prático que simula um engajamento profissional de pentest.
          </p>
        </div>
        <div class="flex-1 min-w-0 flex justify-center lg:justify-end">
          <img
            src="/illustrations/Emblema Cibernético EWPT.webp"
            alt="EWPT - Effront Web Penetration Tester"
            class="w-full rounded-xl"
          >
        </div>
      </div>
    </section>

    <!-- ==================== OVERVIEW ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto grid grid-cols-1 lg:grid-cols-2 gap-12 lg:gap-16">
        <div>
          <h2
            class="text-2xl sm:text-3xl font-extrabold text-white leading-tight"
            style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
          >
            O que é a EWPT
          </h2>
          <p class="mt-5 text-white/40 leading-relaxed">
            A EWPT é uma certificação hands-on que avalia sua capacidade de conduzir um teste de penetração web completo, da fase de reconhecimento até a entrega de um relatório profissional com classificação de severidade, evidências e recomendações.
          </p>
          <p class="mt-4 text-white/40 leading-relaxed">
            Diferente de exames de múltipla escolha, o candidato recebe acesso a aplicações web reais com vulnerabilidades e precisa demonstrar habilidade técnica e capacidade de comunicação profissional.
          </p>
        </div>
        <div>
          <h3
            class="text-lg font-bold text-white mb-4"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Para quem é
          </h3>
          <ul class="space-y-3">
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Estudantes que completaram a trilha de Web Penetration Testing
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Profissionais de segurança buscando validar habilidades em pentest web
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Bug hunters que querem formalizar conhecimento com uma certificação prática
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Desenvolvedores que querem entender segurança ofensiva para escrever código mais seguro
            </li>
          </ul>

          <h3
            class="text-lg font-bold text-white mt-8 mb-4"
            style="font-family: 'Bricolage Grotesque', sans-serif;"
          >
            Pré-requisitos
          </h3>
          <ul class="space-y-3">
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Fundamentos de redes (TCP/IP, HTTP, DNS)
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Familiaridade com Linux e linha de comando
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Conhecimento básico de HTML, JavaScript e SQL
            </li>
            <li class="flex items-start gap-3 text-white/40">
              <span class="mt-1.5 w-1.5 h-1.5 rounded-full bg-white/30 shrink-0" />
              Uso de ferramentas como Burp Suite, Nmap, ffuf
            </li>
          </ul>
        </div>
      </div>
    </section>

    <!-- ==================== EXAM PROCESS ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-12"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Como funciona
        </h2>

        <div class="grid grid-cols-1 sm:grid-cols-5 gap-4">
          <div
            v-for="s in steps"
            :key="s.num"
            class="rounded-xl p-5"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <span
              class="text-xs font-bold text-white/25 tracking-widest"
              style="font-family: 'JetBrains Mono', monospace;"
            >{{ s.num }}</span>
            <h3
              class="mt-3 text-sm font-bold text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ s.title }}
            </h3>
            <p class="mt-2 text-xs text-white/35 leading-relaxed">
              {{ s.desc }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== SYLLABUS ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-4"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Conteúdo avaliado
        </h2>
        <p class="text-white/40 mb-10 max-w-2xl">
          O exame cobre os tópicos abaixo, todos presentes na trilha de Web Penetration Testing.
        </p>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div
            v-for="mod in modules"
            :key="mod.title"
            class="rounded-xl border border-white/[0.06] p-6 hover:border-white/[0.12] transition-colors"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <div class="flex items-center justify-between gap-3 mb-3">
              <h3
                class="text-base font-bold text-white tracking-tight"
                style="font-family: 'Bricolage Grotesque', sans-serif;"
              >
                {{ mod.title }}
              </h3>
              <span
                class="shrink-0 text-[10px] font-bold tracking-wider uppercase px-2 py-0.5 rounded-full border"
                :class="difficultyColor(mod.difficulty)"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ mod.difficulty }}
              </span>
            </div>
            <div class="flex flex-wrap gap-1.5">
              <span
                v-for="t in mod.topics"
                :key="t"
                class="text-[11px] text-white/35 bg-white/[0.04] rounded px-2 py-0.5"
                style="font-family: 'JetBrains Mono', monospace;"
              >
                {{ t }}
              </span>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== EXAM DETAILS ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-5xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-10"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Detalhes do exame
        </h2>

        <div class="grid grid-cols-2 sm:grid-cols-3 gap-4">
          <div
            v-for="d in examDetails"
            :key="d.label"
            class="rounded-xl p-5"
            style="background: radial-gradient(120% 85% at 12% 0%, rgba(255,255,255,0.04), transparent 58%), rgba(255,255,255,0.015);"
          >
            <p
              class="text-xs text-white/35 uppercase tracking-wider mb-2"
              style="font-family: 'JetBrains Mono', monospace;"
            >
              {{ d.label }}
            </p>
            <p
              class="text-xl font-bold text-white"
              style="font-family: 'Bricolage Grotesque', sans-serif;"
            >
              {{ d.value }}
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== FAQ ==================== -->
    <section class="py-20 px-6 border-t border-white/[0.08]">
      <div class="max-w-3xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight mb-10"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Perguntas frequentes
        </h2>

        <div class="space-y-2">
          <div
            v-for="(item, i) in faq"
            :key="i"
            class="rounded-xl border border-white/[0.06] overflow-hidden"
            style="background: rgba(255,255,255,0.015);"
          >
            <button
              class="w-full flex items-center justify-between gap-4 px-6 py-4 text-left"
              @click="toggleFaq(i)"
            >
              <span class="text-sm font-semibold text-white">{{ item.q }}</span>
              <UIcon
                :name="openFaq === i ? 'i-lucide-chevron-up' : 'i-lucide-chevron-down'"
                class="w-4 h-4 text-white/30 shrink-0"
              />
            </button>
            <div
              v-if="openFaq === i"
              class="px-6 pb-5"
            >
              <p class="text-sm text-white/40 leading-relaxed">
                {{ item.a }}
              </p>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- ==================== CTA ==================== -->
    <section
      class="py-20 px-6 border-t border-white/[0.08] text-center"
      style="background: radial-gradient(ellipse 80% 65% at 50% 100%, rgba(255,255,255,0.03) 0%, transparent 70%);"
    >
      <div class="max-w-2xl mx-auto">
        <h2
          class="text-2xl sm:text-3xl font-extrabold text-white leading-tight"
          style="font-family: 'Bricolage Grotesque', sans-serif; letter-spacing: -0.03em;"
        >
          Comece pela trilha
        </h2>
        <p class="mt-4 text-white/40 leading-relaxed">
          Complete a trilha de Web Penetration Testing para desbloquear o exame de certificação EWPT.
        </p>
        <div class="mt-8">
          <NuxtLink
            to="/trilhas"
            class="inline-flex items-center justify-center px-6 py-3 bg-white text-black text-sm font-semibold rounded-md hover:bg-white/90 transition-colors"
          >
            Ver trilhas
          </NuxtLink>
        </div>
      </div>
    </section>
  </div>
</template>
