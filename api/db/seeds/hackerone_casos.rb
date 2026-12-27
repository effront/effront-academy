# frozen_string_literal: true

# Anexa uma secao "Casos reais (HackerOne)" ao final das aulas de vulnerabilidade
# web, autenticacao e reconhecimento. Os casos vem de relatorios publicos ja
# divulgados no HackerOne, curados em db/seeds/hackerone_casos.md (frase de
# enquadramento em PT-BR, link original e recompensa). Ancora a teoria em
# incidentes reais sem espelhar nem republicar os relatorios.
#
# Padrao de patch in-place idempotente (como web_prereq_callouts.rb): opera sobre
# a LessonVersion publicada atual, marcador em comentario HTML evita insercao dupla,
# e roda a cada db:seed. A fonte de conteudo base (RoadMapPentest) nao vai para prod,
# por isso o patch vive aqui e e commitado.

HACKERONE_CASOS_MARKER = "<!-- ef:casos-hackerone -->"

HACKERONE_CASOS_INTRO = <<~INTRO.strip
  ## Casos reais (HackerOne)

  Para ver esta vulnerabilidade no mundo real, aqui estão relatórios públicos já divulgados no HackerOne. Cada caso traz a frase de contexto, o link original do relatório e a recompensa, quando houve.
INTRO

# Le db/seeds/hackerone_casos.md e devolve um Hash slug => bloco de bullets (string).
def parse_hackerone_casos(path)
  return {} unless File.exist?(path)

  casos = {}
  slug_atual = nil
  File.read(path, encoding: "utf-8").each_line do |linha|
    if (m = linha.match(/\A###\s+(\S+)\s*\z/))
      slug_atual = m[1]
      casos[slug_atual] = []
    elsif linha.start_with?("#")
      slug_atual = nil
    elsif slug_atual && linha.start_with?("- ")
      casos[slug_atual] << linha.rstrip
    end
  end
  casos.transform_values { |bullets| bullets.join("\n") }
end

def append_hackerone_casos(version, bloco)
  raw = version.content_raw.to_s
  return false if raw.include?(HACKERONE_CASOS_MARKER)

  secao = "#{HACKERONE_CASOS_MARKER}\n\n#{HACKERONE_CASOS_INTRO}\n\n#{bloco}\n"
  new_raw = "#{raw.rstrip}\n\n#{secao}"
  html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(new_raw))
  version.update!(content_raw: new_raw, content_html: html)
  true
end

casos_path = File.join(__dir__, "hackerone_casos.md")
casos = parse_hackerone_casos(casos_path)
adicionadas = 0

casos.each do |slug, bloco|
  next if bloco.blank?

  lesson = Lesson.find_by(slug: slug)
  next unless lesson

  version = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  next unless version

  adicionadas += 1 if append_hackerone_casos(version, bloco)
end

Rails.logger.debug { "hackerone_casos: #{adicionadas} aula(s) com secao de casos reais" }
