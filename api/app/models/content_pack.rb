# frozen_string_literal: true

class ContentPack < ApplicationRecord
  include Hashable

  enum :access_level, { free: 0, essential: 1, complete: 2 }
  enum :status, { draft: 0, published: 1, archived: 2 }

  has_many :content_pack_versions, dependent: :destroy
  has_many :lessons, dependent: :nullify
  has_many :challenges, dependent: :nullify
  has_many :lab_templates, dependent: :nullify

  validates :slug, presence: true, uniqueness: true
  validates :name, presence: true

  scope :visible, -> { where(status: :published) }

  def current_version
    content_pack_versions.where(status: :imported).order(imported_at: :desc).first
  end
end
