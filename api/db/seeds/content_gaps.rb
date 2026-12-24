# frozen_string_literal: true

# Carrega conteudo das aulas que nasceram sem conteudo (gaps), a partir de
# markdown COMMITADO em db/seeds/content_gaps/*.md (ao contrario do content_all.rb,
# que le de um repo local dev-only). Roda em prod via db:seed e e idempotente.
# Tambem roda standalone: bundle exec rails runner db/seeds/content_gaps.rb
require "digest"
require "redcarpet"

content_gaps_dir = File.join(__dir__, "content_gaps")
if Dir.exist?(content_gaps_dir)
  gaps_renderer = Redcarpet::Markdown.new(
    Redcarpet::Render::HTML.new(hard_wrap: true, fenced_code_blocks: true),
    fenced_code_blocks: true,
    tables: true,
    autolink: true,
    strikethrough: true,
    no_intra_emphasis: true
  )

  Dir.glob(File.join(content_gaps_dir, "*.md")).each do |path|
    slug = File.basename(path, ".md")
    lesson = Lesson.find_by(slug: slug)
    unless lesson
      Rails.logger.debug { "content_gaps SKIP (aula inexistente): #{slug}" }
      next
    end

    raw = File.read(path, encoding: "utf-8")
    raw = raw.sub(/\A---\s*\n.*?\n---\s*\n/m, "") # remove front matter YAML se houver
    raw = raw.strip
    next if raw.empty?

    checksum = Digest::SHA256.hexdigest(raw)
    existing = lesson.lesson_versions.find_by(checksum: checksum)
    if existing
      existing.update!(status: :published) unless existing.published?
      next
    end

    lesson.lesson_versions.where(status: :published).update_all(status: :superseded)
    LessonVersion.create!(
      lesson: lesson,
      content_raw: raw,
      content_html: gaps_renderer.render(raw),
      checksum: checksum,
      git_sha: Digest::SHA256.hexdigest("#{slug}:#{checksum}"),
      status: :published,
      front_matter: {}
    )
    Rails.logger.debug { "content_gaps CREATED: #{slug} (#{raw.length} bytes)" }
  end
end
