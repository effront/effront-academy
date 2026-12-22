# frozen_string_literal: true

class EnrollmentBlueprint < Blueprinter::Base
  identifier :hashid

  fields :status, :created_at, :completed_at

  field :progress do |enrollment, options|
    (options[:progress] || {})[enrollment.learning_path_id] || { total: 0, completed: 0, percentage: 0 }
  end

  association :learning_path, blueprint: LearningPathSummaryBlueprint
end
