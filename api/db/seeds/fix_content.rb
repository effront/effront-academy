# frozen_string_literal: true

require "digest"

ROADMAP = "/home/bullet/PROJETOS/RoadMapPentest"

# Correcoes de mapeamento
FIXES = {
  "idor" => "05 - Autenticação, Sessão e Controle de Acesso/5.3 - IDOR e BOLA/readme.md",
  "tipos-de-atacantes" => "01 - Fundamentos de Segurança/1.5 - Threat Modeling/readme.md",
  "enumeracao-dns" => "03 - Reconhecimento e Enumeração/3.3 - Nmap e Enumeração de Serviços/readme.md",
  "owasp-top-10" => "01 - Fundamentos de Segurança/1.3 - OWASP Top 10, CWE e CVSS/readme.md"
}.freeze

# Modulo 09 - extrair secoes do readme unico
MODULE_09_SECTIONS = {
  "trilhas-de-carreira" => { start: "## Trilhas de carreira", stop: "## Certificacoes" },
  "certificacoes" => { start: "## Certificacoes", stop: "## Laboratorios permanentes" },
  "laboratorios-permanentes" => { start: "## Laboratorios permanentes", stop: "## Rotina" },
  "rotina-e-comunidades" => { start: "## Rotina", stop: "## O que nao fazer" }
}.freeze

renderer = Redcarpet::Markdown.new(
  Redcarpet::Render::HTML.new(hard_wrap: true, fenced_code_blocks: true),
  fenced_code_blocks: true,
  tables: true,
  autolink: true,
  strikethrough: true,
  no_intra_emphasis: true
)

def seed_version(lesson, raw, renderer)
  checksum = Digest::SHA256.hexdigest(raw)
  existing = lesson.lesson_versions.find_by(checksum: checksum)
  if existing
    existing.update!(status: :published) unless existing.published?
    return :skipped
  end

  lesson.lesson_versions.where(status: :published).update_all(status: :superseded)

  html = renderer.render(raw)
  git_sha = Digest::SHA256.hexdigest("fix:#{lesson.slug}:#{checksum}")

  LessonVersion.create!(
    lesson: lesson,
    content_raw: raw,
    content_html: html,
    checksum: checksum,
    git_sha: git_sha,
    status: :published
  )
  :created
end

Rails.logger.debug "=== Corrigindo mapeamentos errados ==="

FIXES.each do |slug, readme_path|
  lesson = Lesson.find_by(slug: slug)
  unless lesson
    Rails.logger.debug { "SKIP: #{slug} (lesson not found)" }
    next
  end

  full_path = File.join(ROADMAP, readme_path)
  unless File.exist?(full_path)
    Rails.logger.debug { "SKIP: #{slug} (file missing: #{readme_path})" }
    next
  end

  raw = File.read(full_path, encoding: "utf-8")
  result = seed_version(lesson, raw, renderer)
  Rails.logger.debug { "#{result.to_s.upcase}: #{slug} <- #{readme_path.split('/').last(2).join('/')}" }
end

Rails.logger.debug "\n=== Corrigindo modulo 09 (secoes separadas) ==="

mod09_path = File.join(ROADMAP, "09 - Próximos Passos/readme.md")
mod09_raw = File.read(mod09_path, encoding: "utf-8")
mod09_lines = mod09_raw.lines

MODULE_09_SECTIONS.each do |slug, range|
  lesson = Lesson.find_by(slug: slug)
  unless lesson
    Rails.logger.debug { "SKIP: #{slug} (lesson not found)" }
    next
  end

  start_idx = mod09_lines.index { |l| l.strip.start_with?(range[:start]) }
  stop_idx = mod09_lines.index { |l| l.strip.start_with?(range[:stop]) }

  unless start_idx
    Rails.logger.debug { "SKIP: #{slug} (section '#{range[:start]}' not found)" }
    next
  end

  section_lines = stop_idx ? mod09_lines[start_idx...stop_idx] : mod09_lines[start_idx..]
  # Promote ## to # for standalone lesson
  raw = section_lines.join
  raw = raw.sub(/^## /, "# ")

  result = seed_version(lesson, raw, renderer)
  Rails.logger.debug { "#{result.to_s.upcase}: #{slug} <- secao '#{range[:start]}'" }
end

Rails.logger.debug "\n=== Verificacao final ==="
without = Lesson.published.select { |l| l.current_version.nil? }
if without.any?
  Rails.logger.debug { "SEM CONTEUDO: #{without.map(&:slug).join(', ')}" }
else
  Rails.logger.debug { "TODAS AS #{Lesson.published.count} AULAS TEM CONTEUDO" }
end

# Verificar se cada aula mostra conteudo coerente com o titulo
Rails.logger.debug "\n=== Checagem de coerencia (aulas corrigidas) ==="
(FIXES.keys + MODULE_09_SECTIONS.keys).each do |slug|
  lesson = Lesson.find_by(slug: slug)
  next unless lesson

  v = lesson.current_version
  first = v&.content_raw&.lines&.first&.strip || "NO CONTENT"
  Rails.logger.debug { "  #{slug}: #{first[0..80]}" }
end
