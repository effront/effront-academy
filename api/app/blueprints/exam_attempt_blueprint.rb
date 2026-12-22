# frozen_string_literal: true

class ExamAttemptBlueprint < Blueprinter::Base
  identifier :hashid

  fields :attempt_number, :status, :score, :started_at, :lab_expires_at,
         :report_deadline, :report_submitted_at, :graded_at, :created_at

  field :certification do |attempt|
    cert = attempt.certification
    { hashid: cert.hashid, title: cert.title, abbreviation: cert.abbreviation }
  end

  field :current_score do |attempt|
    attempt.current_score
  end

  field :max_score do |attempt|
    attempt.max_score
  end

  view :detail do
    field :engagement_letter
    field :instructor_feedback

    field :flags do |attempt|
      attempt.exam_flags.order(:order_position).map do |f|
        {
          hashid: f.hashid,
          label: f.label,
          points: f.points,
          submitted: f.submitted,
          submitted_at: f.submitted_at
        }
      end
    end
  end
end
