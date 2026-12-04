# frozen_string_literal: true

class CourseModuleBlueprint < Blueprinter::Base
  identifier :hashid

  fields :slug, :title, :description, :position

  view :detail do
    association :lessons, blueprint: LessonBlueprint
  end
end
