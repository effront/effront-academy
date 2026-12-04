# frozen_string_literal: true

class QuizAttemptBlueprint < Blueprinter::Base
  identifier :id

  fields :score, :passed, :submitted_at, :created_at
end
