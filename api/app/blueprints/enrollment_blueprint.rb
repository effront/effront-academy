# frozen_string_literal: true

class EnrollmentBlueprint < Blueprinter::Base
  identifier :hashid

  fields :status, :created_at, :completed_at

  association :learning_path, blueprint: LearningPathBlueprint
end
