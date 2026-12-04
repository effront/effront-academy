# frozen_string_literal: true

class ImportRunBlueprint < Blueprinter::Base
  identifier :id

  fields :git_sha, :log, :created_at, :updated_at
  field :status, name: :status
end
