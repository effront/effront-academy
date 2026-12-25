# frozen_string_literal: true

class ContentPackVersion < ApplicationRecord
  include Hashable

  enum :status, {
    pending: 0,
    verified: 1,
    failed: 2,
    imported: 3,
    superseded: 4
  }

  belongs_to :content_pack
  belongs_to :content_pack_key, optional: true
  has_many :content_pack_imports, dependent: :destroy

  validates :version, presence: true, uniqueness: { scope: :content_pack_id }

  scope :active, -> { where(status: :imported) }

  def slug
    content_pack&.slug
  end
end
