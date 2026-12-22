# frozen_string_literal: true

module Api
  module V1
    module Admin
      class CertificationsController < BaseController
        def index
          certifications = Certification.order(:title)
          render json: CertificationBlueprint.render(certifications)
        end

        def show
          certification = Certification.find_by!(slug: params.expect(:slug))
          render json: CertificationBlueprint.render(certification)
        end

        def create
          certification = Certification.create!(certification_params)
          render json: CertificationBlueprint.render(certification), status: :created
        end

        def update
          certification = Certification.find_by!(slug: params.expect(:slug))
          certification.update!(certification_params)
          render json: CertificationBlueprint.render(certification)
        end

        def stats
          render json: {
            vouchers: voucher_stats,
            exams: exam_stats,
            pass_rate: compute_pass_rate,
            average_score: compute_average_score,
            revenue_cents: compute_revenue_cents,
            recent_activity: recent_exam_activity
          }
        end

        private

        def certification_params
          params.expect(certification: %i[
                          slug title abbreviation description exam_duration_days
                          report_deadline_days passing_score retake_start_deadline_days
                          voucher_price badge_image_url status required_path_id
                        ])
        end

        def voucher_stats
          counts = ExamVoucher.group(:status).count
          {
            total: counts.values.sum,
            unused: counts.fetch("unused", 0),
            redeemed: counts.fetch("redeemed", 0),
            expired: counts.fetch("expired", 0),
            revoked: counts.fetch("revoked", 0)
          }
        end

        def exam_stats
          counts = ExamAttempt.group(:status).count
          {
            total: counts.values.sum,
            pending: counts.fetch("pending", 0),
            active: counts.fetch("active", 0),
            passed: counts.fetch("passed", 0),
            failed: counts.fetch("failed", 0),
            expired: counts.fetch("expired", 0)
          }
        end

        def compute_pass_rate
          passed = ExamAttempt.passed.count
          failed = ExamAttempt.failed.count
          total_graded = passed + failed
          return 0.0 if total_graded.zero?

          (passed.to_f / total_graded * 100).round(1)
        end

        def compute_average_score
          avg = ExamAttempt.where(status: %i[passed failed])
                           .where.not(score: nil)
                           .average(:score)
          avg ? avg.to_f.round(1) : 0.0
        end

        def compute_revenue_cents
          ExamVoucher.where(source: "purchase")
                     .joins(:certification)
                     .sum("certifications.voucher_price * 100")
                     .to_i
        end

        def recent_exam_activity
          attempts = ExamAttempt.includes(:user, :certification)
                                .order(updated_at: :desc)
                                .limit(10)

          attempts.map do |attempt|
            {
              type: activity_type(attempt.status),
              user_name: anonymized_user_name(attempt.user),
              certification: attempt.certification.abbreviation,
              timestamp: attempt.updated_at.iso8601
            }
          end
        end

        def activity_type(status)
          {
            "pending" => "voucher_redeemed",
            "active" => "exam_started",
            "lab_completed" => "lab_completed",
            "report_submitted" => "report_submitted",
            "grading" => "grading_in_progress",
            "passed" => "exam_passed",
            "failed" => "exam_failed",
            "expired" => "exam_expired"
          }.fetch(status, status)
        end

        def anonymized_user_name(user)
          name = user.name
          return user.username || "Aluno" if name.blank?

          parts = name.strip.split
          return parts.first if parts.size == 1

          "#{parts.first} #{parts.last[0].upcase}."
        end
      end
    end
  end
end
