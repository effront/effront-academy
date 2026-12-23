# frozen_string_literal: true

class LabTemplate < ApplicationRecord
  include Hashable

  DIFFICULTIES = %w[foundational easy medium hard master].freeze
  # Formato de digest de imagem OCI: algoritmo:hex (sha256 = 64 hex).
  IMAGE_DIGEST_FORMAT = /\Asha256:[0-9a-f]{64}\z/

  enum :access_level, { free: 0, essential: 1, complete: 2 }

  belongs_to :content_pack, optional: true
  has_many :lab_sessions, dependent: :restrict_with_error

  validates :name, presence: true
  validates :docker_image, presence: true, uniqueness: true
  validates :ram_limit, numericality: { greater_than: 0 }
  validates :difficulty, inclusion: { in: DIFFICULTIES }
  validates :image_digest, format: { with: IMAGE_DIGEST_FORMAT }, allow_blank: true
  validate :tmpfs_mounts_are_absolute_paths
  validate :cap_add_entries_are_strings

  # Referencia de imagem enviada ao orquestrador, fixada por digest quando disponivel
  # para evitar que uma tag mutavel seja repuxada com conteudo diferente.
  def resolved_image
    return docker_image if image_digest.blank?

    "#{docker_image.split('@').first}@#{image_digest}"
  end

  private

  def tmpfs_mounts_are_absolute_paths
    return if tmpfs_mounts.blank?

    return if tmpfs_mounts.is_a?(Array) && tmpfs_mounts.all? { |p| p.is_a?(String) && p.start_with?("/") }

    errors.add(:tmpfs_mounts, "deve ser uma lista de caminhos absolutos")
  end

  def cap_add_entries_are_strings
    return if cap_add.blank?

    return if cap_add.is_a?(Array) && cap_add.all? { |c| c.is_a?(String) && c.present? }

    errors.add(:cap_add, "deve ser uma lista de capabilities")
  end
end
