# frozen_string_literal: true

class LessonProgressBlueprint < Blueprinter::Base
  identifier :id

  fields :created_at, :updated_at
  field :status, name: :status
  association :lesson, blueprint: LessonBlueprint
end
