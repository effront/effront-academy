# frozen_string_literal: true

class LearningPathBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :description, :estimated_hours
  field :difficulty, name: :difficulty
  field :status, name: :status

  view :detail do
    association :lessons, blueprint: LessonBlueprint do |path, _options|
      path.path_items.includes(:lesson).order(:position).map(&:lesson)
    end
  end
end
