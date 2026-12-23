# frozen_string_literal: true

module Content
  # Importa uma versao de pack JA verificada para o banco, em transacao unica.
  # Aulas viram LessonVersion (git_sha sintetico "pack:slug@version"); challenges
  # e lab_templates sao idempotentes via find_or_create_by!; access_level de todos
  # e sincronizado com o pack (fonte da verdade). Em falha, rollback total e a
  # versao fica marcada como failed. Nao verifica assinatura (responsabilidade do
  # PackVerifier) - assume entrada confiavel.
  class PackImporter
    Result = Struct.new(:ok, :error_code, :error, :counts, keyword_init: true) do
      def ok? = ok
    end

    def self.call(version:, dir:, import: nil)
      new(version: version, dir: dir, import: import).call
    end

    def initialize(version:, dir:, import: nil)
      @version = version
      @pack = version.content_pack
      @dir = dir.to_s
      @import = import
      @counts = { lessons: 0, challenges: 0, lab_templates: 0 }
    end

    def call
      ActiveRecord::Base.transaction do
        import_lessons
        import_challenges
        import_lab_templates
        supersede_previous
        finalize
      end
      Result.new(ok: true, counts: @counts)
    rescue StandardError => e
      handle_failure(e)
      Result.new(ok: false, error_code: :import_failed, error: e.message)
    end

    private

    def log(level, message, context = {})
      @import&.log!(level, message, context)
    end

    def import_lessons
      Dir.glob(File.join(@dir, "lessons", "*.md")).each do |path|
        import_lesson(path)
      end
    end

    def import_lesson(path)
      raw = File.read(path, encoding: "utf-8")
      parsed = FrontMatterParser.call(raw)
      fm = parsed.front_matter.transform_keys(&:to_s)
      slug = fm["id"].presence || File.basename(path, ".md")
      lesson = upsert_lesson(slug, fm)
      upsert_lesson_version(lesson, raw, parsed)
      @counts[:lessons] += 1
      log("info", "aula importada", slug: slug)
    end

    def upsert_lesson(slug, front_matter)
      course_module = resolve_module(front_matter)
      lesson = Lesson.find_or_initialize_by(course_module: course_module, slug: slug)
      lesson.title = front_matter["title"].presence || lesson.title.presence || slug.humanize
      lesson.duration_minutes = front_matter["duration_minutes"] if front_matter["duration_minutes"].present?
      lesson.xp = front_matter["xp"] if front_matter["xp"].present?
      lesson.lab_type = front_matter["lab_type"] if front_matter["lab_type"].present?
      lesson.access_level = @pack.access_level
      lesson.content_pack = @pack
      lesson.status = :published
      lesson.save!
      lesson
    end

    def resolve_module(front_matter)
      slug = front_matter["module"].presence || @pack.slug
      CourseModule.find_or_create_by!(slug: slug) do |m|
        m.title = front_matter["module_title"].presence || slug.humanize
        m.position = (CourseModule.maximum(:position) || 0) + 1
      end
    end

    def upsert_lesson_version(lesson, raw, parsed)
      html = MarkdownSanitizer.call(MarkdownParser.call(parsed.content))
      checksum = Digest::SHA256.hexdigest(raw)
      git_sha = "pack:#{@pack.slug}@#{@version.version}"
      version = lesson.lesson_versions.find_or_initialize_by(git_sha: git_sha)
      supersede_other_versions(lesson, version)
      version.assign_attributes(
        content_raw: raw, content_html: html, checksum: checksum,
        front_matter: parsed.front_matter, status: :published
      )
      version.save!
    end

    # Mantem uma unica versao publicada por aula sem deletar as antigas
    # (LessonProgress aponta para lesson_version_id e nao pode quebrar).
    def supersede_other_versions(lesson, keep)
      scope = lesson.lesson_versions.where(status: :published)
      scope = scope.where.not(id: keep.id) if keep.persisted?
      scope.update_all(status: LessonVersion.statuses[:superseded], updated_at: Time.current)
    end

    def import_challenges
      Dir.glob(File.join(@dir, "challenges", "*.json")).each do |path|
        import_challenge(JSON.parse(File.read(path)))
      end
    end

    def import_challenge(data)
      slug = data.fetch("slug")
      challenge = Challenge.find_or_initialize_by(slug: slug)
      challenge.assign_attributes(
        name: data["name"].presence || slug.humanize,
        category: data["category"].presence || "misc",
        difficulty: data["difficulty"].presence || "easy",
        description: data["description"],
        xp_reward: data["xp_reward"].to_i
      )
      apply_access(challenge)
      challenge.content_pack = @pack
      challenge.status = :published
      challenge.save!
      @counts[:challenges] += 1
      log("info", "challenge importado", slug: slug)
    end

    def import_lab_templates
      Dir.glob(File.join(@dir, "labs", "*.json")).each do |path|
        import_lab_template(JSON.parse(File.read(path)))
      end
    end

    def import_lab_template(data)
      image = data.fetch("docker_image")
      template = LabTemplate.find_or_initialize_by(docker_image: image)
      template.assign_attributes(
        name: data["name"].presence || image,
        ram_limit: data["ram_limit"].presence || 300,
        difficulty: data["difficulty"].presence || "easy",
        category: data["category"],
        description: data["description"]
      )
      template.access_level = @pack.access_level
      template.content_pack = @pack
      template.save!
      @counts[:lab_templates] += 1
      log("info", "lab template importado", image: image)
    end

    def apply_access(challenge)
      challenge.access_level = @pack.access_level
      challenge.is_free = @pack.free?
    end

    def supersede_previous
      @pack.content_pack_versions
           .where(status: :imported)
           .where.not(id: @version.id)
           .update_all(status: ContentPackVersion.statuses[:superseded], updated_at: Time.current)
    end

    def finalize
      @version.update!(status: :imported, imported_at: Time.current, error_message: nil)
      @import&.update!(status: :completed, finished_at: Time.current)
      AuditEvent.record(
        action: "content_pack.imported",
        auditable: @version,
        metadata: { slug: @pack.slug, version: @version.version, counts: @counts }
      )
      log("info", "import concluido", counts: @counts)
    end

    def handle_failure(error)
      Rails.logger.error("[CONTENT_PACK] import falhou: #{error.message}")
      @version.update_columns(status: ContentPackVersion.statuses[:failed], error_message: error.message.first(500),
                              updated_at: Time.current)
      @import&.update_columns(status: ContentPackImport.statuses[:failed], finished_at: Time.current,
                              updated_at: Time.current)
    end
  end
end
