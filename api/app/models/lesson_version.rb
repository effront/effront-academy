# frozen_string_literal: true

class LessonVersion < ApplicationRecord
  include Hashable

  enum :status, { draft: 0, published: 1, superseded: 2 }

  belongs_to :lesson

  validates :git_sha, presence: true, uniqueness: { scope: :lesson_id }
  validates :checksum, presence: true
  validates :content_html, presence: true
  validates :content_raw, presence: true
end
