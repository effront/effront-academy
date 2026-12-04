# frozen_string_literal: true

class QuizBlueprint < Blueprinter::Base
  identifier :hashid

  fields :version, :passing_score, :time_limit_seconds
  field :status, name: :status

  view :detail do
    association :questions, blueprint: QuestionBlueprint
  end
end
