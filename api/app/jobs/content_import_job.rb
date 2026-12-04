# frozen_string_literal: true

class ContentImportJob < ApplicationJob
  queue_as :default

  def perform(git_sha:)
    repo_url = Rails.application.config.x.content_repo_url
    raise ArgumentError, "content_repo_url not configured" if repo_url.blank?

    import_run = ImportRun.create!(git_sha: git_sha, status: :pending, started_at: Time.current)

    Content::GitImporter.call(
      repo_url: repo_url,
      commit_sha: git_sha,
      import_run: import_run
    )
  end
end
