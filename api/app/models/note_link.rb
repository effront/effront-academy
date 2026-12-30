# frozen_string_literal: true

# Aresta do aluno no grafo: um [[wikilink]] materializado de uma Note (fonte) para
# um alvo leve (outra Note ou uma Lesson). Recomputado no save da Note de origem.
class NoteLink < ApplicationRecord
  TARGET_TYPES = %w[Note Lesson].freeze

  belongs_to :source_note, class_name: "Note"

  validates :target_type, inclusion: { in: TARGET_TYPES, message: "deve ser Note ou Lesson" }
  validates :target_id, presence: { message: "é obrigatório" }

  def target
    case target_type
    when "Note" then Note.find_by(id: target_id)
    when "Lesson" then Lesson.find_by(id: target_id)
    end
  end
end
