# frozen_string_literal: true

class NoteBlueprint < Blueprinter::Base
  field :hashid
  field :kind
  field :note_date
  field :title
  field :body_raw
  field :body_html
  field :tags
  field :archived_at
  field :created_at
  field :updated_at
  field :lesson_hashid do |note|
    note.lesson&.hashid
  end
end
