# frozen_string_literal: true

class Note < ApplicationRecord
  include Hashable
  include PgSearch::Model

  pg_search_scope :search, against: %i[title body_raw], using: { tsearch: { prefix: true } }

  enum :kind, { lesson_note: 0, daily: 1, permanent: 2 }

  belongs_to :user
  belongs_to :lesson, optional: true
  has_many :note_links, foreign_key: :source_note_id, inverse_of: :source_note, dependent: :destroy

  scope :active, -> { where(archived_at: nil) }
  scope :archived, -> { where.not(archived_at: nil) }

  validates :lesson_id, presence: { message: "é obrigatório para nota de aula" }, if: :lesson_note?
  validates :lesson_id, uniqueness: { scope: :user_id, message: "já tem uma nota de aula" }, if: :lesson_note?
  validates :note_date, presence: { message: "é obrigatória para nota de diário" }, if: :daily?
  validates :note_date, uniqueness: { scope: :user_id, message: "já tem uma nota de diário" }, if: :daily?
  validates :title, length: { maximum: 255, message: "não pode ter mais de 255 caracteres" }
  validates :body_raw, length: { maximum: 100_000, message: "não pode ter mais de 100000 caracteres" }

  before_save :render_body_html
  after_save :recompute_note_links, if: :saved_change_to_body_raw?

  # Notas (fonte) do usuario que apontam para o alvo informado. Usada nos
  # endpoints de backlinks de nota e de aula.
  def self.backlinks_for(user, target_type, target_id)
    user.notes.active.includes(:lesson)
        .joins("INNER JOIN note_links ON note_links.source_note_id = notes.id")
        .where(note_links: { target_type: target_type, target_id: target_id })
        .distinct
  end

  # Resolve um alvo de wikilink ([[texto]]) para o registro correspondente: uma Note
  # do mesmo usuario por titulo (case-insensitive), senao uma Lesson por slug ou
  # hashid. Retorna o registro (Note/Lesson) ou nil. Usada no recompute e no
  # endpoint de resolucao que o front chama para navegar inline.
  def self.resolve_target(user, raw, except_id: nil)
    scope = except_id ? user.notes.where.not(id: except_id) : user.notes
    note = scope.where("lower(title) = lower(?)", raw.to_s).first
    return note if note

    Lesson.find_by("lower(slug) = lower(?)", raw.to_s) || Lesson.find_by_hashid(raw.to_s)
  end

  private

  def render_body_html
    self.body_html = Content::MarkdownSanitizer.call(Content::MarkdownParser.call(body_raw))
  end

  # Reparseia os [[alvos]], resolve cada um (Note do mesmo usuario por titulo, senao
  # Lesson por slug ou hashid) e regrava os note_links resolvidos. Alvos que nao
  # resolvem sao ignorados sem quebrar o save.
  def recompute_note_links
    resolved = Content::WikilinkExtractor.call(body_raw)
                                         .filter_map { |raw| resolve_wikilink(raw) }
                                         .uniq { |data| [data[:target_type], data[:target_id]] }
    note_links.destroy_all
    resolved.each { |data| note_links.create!(data) }
  end

  def resolve_wikilink(raw)
    record = self.class.resolve_target(user, raw, except_id: id)
    return nil unless record

    { target_type: record.is_a?(Note) ? "Note" : "Lesson", target_id: record.id, raw: raw }
  end
end
