# frozen_string_literal: true

# Nota-fonte que aponta para um alvo (nota ou aula), usada nos endpoints de backlinks.
class BacklinkBlueprint < Blueprinter::Base
  field(:note_hashid) { |note| note.hashid }
  field :title
  field :kind
  field(:lesson_hashid) { |note| note.lesson&.hashid }
end
