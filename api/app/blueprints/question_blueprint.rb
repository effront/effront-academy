# frozen_string_literal: true

class QuestionBlueprint < Blueprinter::Base
  identifier :id

  fields :body, :position, :explanation
  field :question_type, name: :question_type

  association :choices, blueprint: ChoiceBlueprint
end
