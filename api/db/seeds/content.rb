# frozen_string_literal: true

require "digest"
require "redcarpet"

ROADMAP_BASE = "/home/bullet/PROJETOS/RoadMapPentest"

LESSON_TO_FILE = {
  "cia-triad" => "01 - Fundamentos de Segurança/1.2 - Modelo CIA, Risco e Ameaças/readme.md",
  "tipos-de-atacantes" => "01 - Fundamentos de Segurança/1.1 - Mentalidade, Ética e Legalidade/readme.md",
  "metodologias" => "01 - Fundamentos de Segurança/1.4 - Metodologias de Pentest/readme.md",
  "legalidade" => "01 - Fundamentos de Segurança/1.1 - Mentalidade, Ética e Legalidade/readme.md",
  "osint-fundamentos" => "03 - Reconhecimento e Enumeração/3.1 - OSINT e Google Dorking/readme.md",
  "nmap-basico" => "03 - Reconhecimento e Enumeração/3.3 - Nmap e Enumeração de Serviços/readme.md",
  "enumeracao-dns" => "03 - Reconhecimento e Enumeração/3.2 - Subdomínios e Superfície de Ataque/readme.md",
  "enumeracao-web" => "03 - Reconhecimento e Enumeração/3.4 - Enumeração Web/readme.md",
  "owasp-top-10" => "01 - Fundamentos de Segurança/1.3 - OWASP Top 10, CWE e CVSS/readme.md",
  "xss" => "04 - Vulnerabilidades Web/4.2 - XSS/readme.md",
  "sqli" => "04 - Vulnerabilidades Web/4.1 - SQL Injection e NoSQL/readme.md",
  "ssrf" => "04 - Vulnerabilidades Web/4.5 - SSRF e DNS Rebinding/readme.md",
  "idor" => "05 - Autenticação, Sessão e Controle de Acesso/5.3 - IDOR e BOLA/readme.md"
}.freeze

renderer = Redcarpet::Render::HTML.new(
  hard_wrap: true,
  link_attributes: { target: "_blank", rel: "noopener noreferrer" }
)
markdown = Redcarpet::Markdown.new(renderer,
                                   fenced_code_blocks: true,
                                   tables: true,
                                   autolink: true,
                                   strikethrough: true,
                                   no_intra_emphasis: true,
                                   space_after_headers: true)

created = 0
skipped = 0

LESSON_TO_FILE.each do |slug, relative_path|
  lesson = Lesson.find_by(slug: slug)
  unless lesson
    Rails.logger.debug { "SKIP: lesson '#{slug}' not found in DB" }
    skipped += 1
    next
  end

  filepath = File.join(ROADMAP_BASE, relative_path)
  unless File.exist?(filepath)
    Rails.logger.debug { "SKIP: file not found: #{filepath}" }
    skipped += 1
    next
  end

  content_raw = File.read(filepath, encoding: "utf-8")
  content_html = markdown.render(content_raw)
  checksum = Digest::SHA256.hexdigest(content_raw)
  git_sha = Digest::SHA256.hexdigest("seed:#{slug}:#{checksum}")

  existing = lesson.lesson_versions.find_by(checksum: checksum)
  if existing
    Rails.logger.debug { "SKIP: #{slug} already has version with same checksum" }
    skipped += 1
    next
  end

  lesson.lesson_versions.where(status: :published).update_all(status: :superseded)

  lesson.lesson_versions.create!(
    content_raw: content_raw,
    content_html: content_html,
    checksum: checksum,
    git_sha: git_sha,
    status: :published,
    front_matter: { source: relative_path }
  )

  created += 1
  Rails.logger.debug { "OK: #{slug} <- #{relative_path}" }
end

Rails.logger.debug { "\nDone: #{created} created, #{skipped} skipped, #{LessonVersion.count} total versions" }
