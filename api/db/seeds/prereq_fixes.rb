# frozen_string_literal: true

# Correcao de pre-requisitos que apontam para aulas futuras (referencia invalida
# para o futuro). Cada aula cita no corpo um pre-requisito que, na ordem real das
# trilhas (PathItem.position), so aparece DEPOIS. Aqui reescrevemos o trecho para
# citar uma aula que vem antes, ou para suavizar o requisito, sem reordenar nada.
#
# A fonte de conteudo destas aulas e o RoadMapPentest externo (nao commitado), por
# isso a correcao vive aqui, commitada e idempotente: cada substituicao casa o
# texto exato atual e vira no-op depois de aplicada (e tambem se o conteudo base
# ainda nao existir). Roda a cada deploy via db:seed. O fragmento e casado sem o
# marcador de lista, entao a mesma troca serve para content_raw (apos "- ") e para
# content_html (dentro de <li>).

PREREQ_FIXES = {
  # cia-triad e a aula 1 da trilha, nao pode exigir aula ja completada. legalidade
  # (Aspectos Legais e Eticos) vem depois em todas as trilhas.
  "cia-triad" => [
    {
      from: "Ter completado a aula sobre Mentalidade, Etica e Legalidade (recomendado)",
      to: "Disposição para seguir princípios éticos e legais, tema aprofundado na aula de Aspectos Legais e Éticos"
    }
  ],
  # osint-fundamentos vem depois de nmap, enumeracao-dns e subdominios em todas as
  # trilhas onde coexistem, entao deixa de ser pre-requisito ja cumprido.
  "nmap-basico" => [
    {
      from: "Ter completado a aula sobre OSINT e Google Dorking (recomendado)",
      to: "Noções de OSINT e coleta passiva de informação são úteis mas não obrigatórias, o tema é aprofundado mais adiante na trilha"
    }
  ],
  "enumeracao-dns" => [
    {
      from: "Ter completado a aula sobre OSINT e Google Dorking (recomendado)",
      to: "Noções de OSINT e coleta passiva de informação são úteis mas não obrigatórias, o tema é aprofundado mais adiante na trilha"
    }
  ],
  "subdominios-superficie" => [
    {
      from: "Ter completado a aula sobre OSINT e Google Dorking",
      to: "Noções de OSINT e coleta passiva de informação são úteis mas não obrigatórias, o tema é aprofundado mais adiante na trilha"
    }
  ],
  # autenticacao-gestao-sessao vem depois de idor e xss em todas as trilhas onde
  # coexistem, entao vira ponteiro para frente em vez de pre-requisito cumprido.
  "idor" => [
    {
      from: "Conhecer o conceito de sessão e token (aula \"Autenticação e Gestao de Sessão\")",
      to: "Conhecer o conceito de sessão e token, tema aprofundado mais adiante na aula de Autenticação e Gestão de Sessão"
    }
  ],
  "xss" => [
    {
      from: "Conhecer o conceito de cookie de sessão (aula \"Autenticação e Gestao de Sessão\")",
      to: "Conhecer o conceito de cookie de sessão, tema aprofundado mais adiante na aula de Autenticação e Gestão de Sessão"
    }
  ],
  # evidencias-cadeia-custodia vem depois de relatorio-pentest em todas as trilhas
  # onde coexistem, entao removemos o ponteiro para aquela aula e mantemos o
  # requisito pratico de ja ter coletado evidencias em laboratorio.
  "relatorio-pentest" => [
    {
      from: "Ter coletado evidências de pelo menos três findings em laboratório (aula de Evidências e Cadeia de Custódia)",
      to: "Ter coletado evidências de pelo menos três findings em laboratório"
    }
  ]
}.freeze

def apply_prereq_fix(version, replacements)
  raw = version.content_raw.to_s
  html = version.content_html.to_s
  changed = false

  replacements.each do |pair|
    next unless raw.include?(pair[:from]) || html.include?(pair[:from])

    raw = raw.gsub(pair[:from], pair[:to])
    html = html.gsub(pair[:from], pair[:to])
    changed = true
  end

  return false unless changed

  version.update!(content_raw: raw, content_html: html)
  true
end

fixed = 0
PREREQ_FIXES.each do |slug, replacements|
  lesson = Lesson.find_by(slug: slug)
  next unless lesson

  version = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  next unless version

  fixed += 1 if apply_prereq_fix(version, replacements)
end

Rails.logger.debug { "prereq_fixes: #{fixed} aula(s) corrigida(s)" }
