# frozen_string_literal: true

require "digest"

# Fase 4 (extras de cobertura) do aproveitamento de conteudo externo. Fecha as
# lacunas que a auditoria das fontes apontou como genuinamente nao absorvidas:
#   - aula NOVA de Falhas de Logica de Negocio (lacuna real da Fonte B, sem aula hoje);
#   - enriquecimento de subdominios-superficie com o Amass v5 (CLI nova, Kit02);
#   - enriquecimento de metodologias com o termo de autorizacao e escopo (Kit01).
#
# Padrao (igual conteudo_br_fase2.rb): conteudo vive em db/seeds/aulas_fase4/*.md
# (commitado; a fonte base RoadMapPentest nao vai para producao). Idempotente:
# aula nova so publica versao com checksum inedito; enriquecimento usa marcador em
# comentario HTML; path item usa find_or_create e nao duplica. Roda a cada db:seed.

FASE4_DIR = File.join(__dir__, "aulas_fase4")
FASE4_ENRICH_MARKER = "<!-- ef:fase4-extra -->"

def fase4_read(name)
  path = File.join(FASE4_DIR, name)
  return nil unless File.exist?(path)

  body = File.read(path, encoding: "utf-8").strip
  body.empty? ? nil : body
end

# Anexa um recorte ao fim de uma aula existente, sem apagar o conteudo atual. O
# marcador evita duplicar em re-seeds.
def fase4_enrich(slug, file)
  body = fase4_read(file)
  lesson = Lesson.find_by(slug: slug)
  return false if body.nil? || lesson.nil?

  version = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
  return false if version.nil?

  raw = version.content_raw.to_s
  return false if raw.include?(FASE4_ENRICH_MARKER)

  new_raw = "#{raw.rstrip}\n\n#{FASE4_ENRICH_MARKER}\n\n#{body}\n"
  version.update!(
    content_raw: new_raw,
    content_html: Content::MarkdownSanitizer.call(Content::MarkdownParser.call(new_raw))
  )
  true
end

# --- Aula nova: Falhas de Logica de Negocio (modulo de vulnerabilidades web) ---
mod_web_logic = CourseModule.find_or_create_by!(slug: "vulnerabilidades-web") do |m|
  m.title = "Vulnerabilidades Web"
  m.position = 4
end

business_logic_lesson = Lesson.find_or_create_by!(course_module: mod_web_logic, slug: "business-logic") do |l|
  l.title = "Falhas de Lógica de Negócio"
  l.access_level = :essential
  l.duration_minutes = 45
  l.xp = 80
  l.status = :published
end

bl_body = fase4_read("business-logic.md")
if bl_body
  bl_checksum = Digest::SHA256.hexdigest(bl_body)
  unless business_logic_lesson.lesson_versions.exists?(checksum: bl_checksum, status: :published)
    business_logic_lesson.lesson_versions.where(status: :published).update_all(status: :superseded)
    LessonVersion.create!(
      lesson: business_logic_lesson,
      content_raw: bl_body,
      content_html: Content::MarkdownSanitizer.call(Content::MarkdownParser.call(bl_body)),
      checksum: bl_checksum,
      git_sha: "seed-business-logic-v1",
      front_matter: {},
      status: :published
    )
  end

  # Entra nas trilhas que ja incluem o modulo de vulnerabilidades web, como item
  # OPCIONAL (required:false) para nao invalidar conclusoes existentes. Idempotente.
  %w[do-zero-ao-pentest seguranca-ofensiva-essencial].each do |path_slug|
    path = LearningPath.find_by(slug: path_slug)
    next if path.nil?
    next if PathItem.exists?(learning_path: path, lesson: business_logic_lesson)

    next_position = (PathItem.where(learning_path: path).maximum(:position) || 0) + 1
    PathItem.create!(learning_path: path, lesson: business_logic_lesson, position: next_position, required: false)
  end
end

# --- Enriquecimentos de aulas existentes ---
fase4_enrich("subdominios-superficie", "amass-v5.md")
fase4_enrich("metodologias", "termo-autorizacao.md")

Rails.logger.debug { "conteudo_fase4_extras: aula de logica de negocio + enriquecimentos (amass v5, termo de autorizacao)" }
