# frozen_string_literal: true

class ImportRun < ApplicationRecord
  enum :status, { pending: 0, running: 1, completed: 2, failed: 3 }

  validates :git_sha, presence: true
end
