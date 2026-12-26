# frozen_string_literal: true

module Api
  module V1
    class ProfilesController < BaseController
      skip_before_action :authenticate_user!

      def show
        user = User.find_by!(username: params.expect(:username))

        render json: {
          user: user_data(user),
          stats: stats_data(user),
          activity: activity_data(user),
          paths: paths_data(user),
          certificates: certificates_data(user),
          exam_certifications: exam_certifications_data(user)
        }
      end

      private

      def user_data(user)
        total_xp = user.total_xp
        rank = Learning::RankService.for_xp(total_xp)
        {
          username: user.username,
          name: user.name,
          avatar_url: user.avatar_url,
          bio: user.bio,
          created_at: user.created_at,
          total_xp: total_xp,
          level: total_xp / 1000,
          rank: rank[:rank],
          next_rank: rank[:next_rank],
          rank_floor_xp: rank[:rank_floor_xp],
          next_rank_xp: rank[:next_rank_xp],
          tier: user.tier,
          hat_color: user.hat_color,
          profile_banner: user.profile_banner,
          github_url: user.github_url,
          linkedin_url: user.linkedin_url,
          twitter_url: user.twitter_url,
          youtube_url: user.youtube_url,
          reddit_url: user.reddit_url,
          website_url: user.website_url,
          show_cert_badges: user.show_cert_badges
        }
      end

      def stats_data(user)
        {
          lessons_completed: user.lesson_progress.where(status: :completed).count,
          paths_enrolled: user.enrollments.where(status: :active).count,
          paths_completed: user.enrollments.where(status: :completed).count,
          certificates: user.certificates.count,
          current_streak: user.current_streak,
          longest_streak: user.longest_streak
        }
      end

      def activity_data(user)
        start_date = 365.days.ago.to_date

        xp_by_day = user.xp_events
                        .where(created_at: start_date.beginning_of_day..)
                        .group("DATE(created_at)")
                        .count

        lesson_by_day = user.lesson_progress
                            .where(completed_at: start_date.beginning_of_day..)
                            .where.not(completed_at: nil)
                            .group("DATE(completed_at)")
                            .count

        merged = {}
        (start_date..Date.current).each { |d| merged[d.to_s] = 0 }
        xp_by_day.each { |d, c| merged[d.to_s] = (merged[d.to_s] || 0) + c }
        lesson_by_day.each { |d, c| merged[d.to_s] = (merged[d.to_s] || 0) + c }

        merged
      end

      def paths_data(user)
        user.enrollments.includes(learning_path: { path_items: :lesson }).map do |enrollment|
          path = enrollment.learning_path
          total = path.path_items.count
          completed = user.lesson_progress
                          .where(lesson_id: path.path_items.select(:lesson_id), status: :completed)
                          .count

          {
            title: path.title,
            slug: path.slug,
            status: enrollment.status,
            total_lessons: total,
            completed_lessons: completed,
            progress_percent: total.positive? ? (completed * 100.0 / total).round : 0
          }
        end
      end

      def certificates_data(user)
        user.certificates.where(certification_id: nil).includes(:learning_path).map do |cert|
          {
            code: cert.code,
            path_title: cert.learning_path.title,
            issued_at: cert.issued_at
          }
        end
      end

      # Certificacoes de exame (ECWP) com a badge. So aparecem no perfil publico
      # quando o dono ativou a exibicao (opt-in via show_cert_badges).
      def exam_certifications_data(user)
        return [] unless user.show_cert_badges

        user.certificates.where.not(certification_id: nil).includes(:certification).map do |cert|
          {
            code: cert.code,
            abbreviation: cert.certification.abbreviation,
            certification_title: cert.certification.title,
            badge_image_url: cert.certification.badge_image_url,
            issued_at: cert.issued_at
          }
        end
      end
    end
  end
end
