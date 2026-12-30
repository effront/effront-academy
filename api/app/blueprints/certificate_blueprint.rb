# frozen_string_literal: true

class CertificateBlueprint < Blueprinter::Base
  identifier :hashid

  fields :code, :issued_at, :pdf_url, :created_at

  field :path_title do |cert|
    cert.learning_path.title
  end

  field :path_slug do |cert|
    cert.learning_path.slug
  end

  field :estimated_hours do |cert|
    cert.learning_path.estimated_hours
  end

  # Presente apenas no certificado profissional de exame (ex: ECWP); NULL no
  # certificado de conclusao de trilha. Permite o front diferenciar os dois.
  field :certification_abbreviation do |cert|
    cert.certification&.abbreviation
  end

  field :certification_title do |cert|
    cert.certification&.title
  end

  view :detail do
    field :user_name do |cert|
      cert.user.name || cert.user.username
    end

    field :path_description do |cert|
      cert.learning_path.description
    end

    field :is_owner do |cert, options|
      options[:current_user]&.id == cert.user_id
    end
  end
end
