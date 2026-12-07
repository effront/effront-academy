# frozen_string_literal: true

module Content
  class GitImporter
    REPO_DIR = Rails.root.join("tmp/git_imports").freeze

    def self.call(repo_url:, commit_sha:, import_run:)
      new(repo_url: repo_url, commit_sha: commit_sha, import_run: import_run).call
    end

    def initialize(repo_url:, commit_sha:, import_run:)
      raise ArgumentError, "Invalid commit SHA" unless commit_sha.match?(/\A[0-9a-f]{7,128}\z/i)

      @repo_url = repo_url
      @commit_sha = commit_sha
      @import_run = import_run
      @log = []
    end

    def call
      @import_run.update!(status: :running, started_at: Time.current)
      repo_path = clone_or_fetch

      lessons = Lesson.all
      created = 0
      skipped = 0

      lessons.find_each do |lesson|
        readme = find_readme(repo_path, lesson.slug)
        next unless readme

        raw = File.read(readme, encoding: "utf-8")
        checksum = Digest::SHA256.hexdigest(raw)

        if lesson.current_version&.checksum == checksum
          skipped += 1
          @log << "SKIP: #{lesson.slug} (unchanged)"
          next
        end

        parsed = FrontMatterParser.call(raw)
        html = MarkdownParser.call(parsed.content)
        sanitized = MarkdownSanitizer.call(html)

        lesson.lesson_versions.where(status: :published).update_all(status: :superseded)
        LessonVersion.create!(
          lesson: lesson,
          content_raw: raw,
          content_html: sanitized,
          checksum: checksum,
          git_sha: @commit_sha,
          front_matter: parsed.front_matter,
          status: :published
        )
        created += 1
        @log << "CREATED: #{lesson.slug}"
      end

      result = { created: created, skipped: skipped, total: lessons.count }
      @import_run.update!(status: :completed, finished_at: Time.current, log: @log.join("\n"))
      result
    rescue StandardError => e
      @import_run.update!(status: :failed, finished_at: Time.current,
                          log: "#{@log.join("\n")}\nERROR: #{e.message}")
      raise
    end

    private

    def clone_or_fetch
      repo_path = REPO_DIR.join(Digest::SHA256.hexdigest(@repo_url))
      FileUtils.mkdir_p(REPO_DIR)

      if Dir.exist?(repo_path.join(".git").to_s)
        # nosemgrep: ruby.lang.security.dangerous-exec.dangerous-exec
        system("git", "-C", repo_path.to_s, "fetch", "--depth=1", "origin", @commit_sha,
               exception: true)
        # nosemgrep: ruby.lang.security.dangerous-exec.dangerous-exec
        system("git", "-C", repo_path.to_s, "checkout", "FETCH_HEAD",
               exception: true)
      else
        # nosemgrep: ruby.lang.security.dangerous-exec.dangerous-exec
        system("git", "clone", "--depth=1", @repo_url, repo_path.to_s,
               exception: true)
        if @commit_sha.present?
          # nosemgrep: ruby.lang.security.dangerous-exec.dangerous-exec
          system("git", "-C", repo_path.to_s, "fetch", "--depth=1", "origin", @commit_sha,
                 exception: true)
          # nosemgrep: ruby.lang.security.dangerous-exec.dangerous-exec
          system("git", "-C", repo_path.to_s, "checkout", "FETCH_HEAD",
                 exception: true)
        end
      end

      repo_path
    end

    def find_readme(repo_path, slug)
      Dir.glob(File.join(repo_path.to_s, "**", "readme.md")).find do |path|
        dir = File.basename(File.dirname(path))
        dir.downcase.gsub(/[^a-z0-9]+/, "-").include?(slug.gsub(/[^a-z0-9]+/, "-"))
      end
    end
  end
end
