# frozen_string_literal: true

class CertificateBlueprint < Blueprinter::Base
  identifier :id

  fields :code, :issued_at, :pdf_url, :created_at

  view :detail do
    association :user, blueprint: UserBlueprint
    association :learning_path, blueprint: LearningPathBlueprint
  end
end
