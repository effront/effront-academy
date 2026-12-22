# frozen_string_literal: true

class ExamEnvironmentBlueprint < Blueprinter::Base
  identifier :hashid

  fields :name, :docker_compose_file, :target_apps, :flags, :ram_limit_mb,
         :status, :created_at, :updated_at

  field :certification do |env|
    cert = env.certification
    { hashid: cert.hashid, title: cert.title, abbreviation: cert.abbreviation }
  end

  field :lab_sessions_count do |env|
    env.exam_lab_sessions.count
  end
end
