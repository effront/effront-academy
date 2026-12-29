# frozen_string_literal: true

module Learning
  # Agrega, em poucas queries, o retrato de progresso do aluno para o painel
  # /progresso: streak, atividade (heatmap 12 semanas), aulas, XP (periodo vs
  # anterior), acerto em quizzes, progresso por trilha, certificacoes perseguidas,
  # posicao no ranking e proximo passo. Reusa os servicos ja existentes e agrupa
  # por dia no fuso America/Sao_Paulo. Nao substitui o GET /v1/progress atual.
  class ProgressSummary
    TZ = "America/Sao_Paulo"
    ACTIVITY_DAYS = 84
    PERIODS = { week: 7, month: 30, total: nil }.freeze
    MAX_CERTIFICATIONS = 3

    def self.call(user, period: :week)
      new(user, period).call
    end

    def initialize(user, period)
      @user = user
      @period = PERIODS.key?(period.to_sym) ? period.to_sym : :week
    end

    def call
      {
        period: period,
        range: range_payload,
        streak: streak_payload,
        activity: activity_payload,
        lessons: lessons_payload,
        xp: xp_payload,
        quizzes: quizzes_payload,
        paths: paths_payload,
        certifications: certifications_payload,
        ranking: ranking_payload,
        next_step: next_step_payload
      }
    end

    private

    attr_reader :user, :period

    def days
      PERIODS[period]
    end

    def period_start
      return nil if days.nil?

      days.days.ago.in_time_zone(TZ).beginning_of_day
    end

    def previous_start
      return nil if days.nil?

      (days * 2).days.ago.in_time_zone(TZ).beginning_of_day
    end

    def range_payload
      { from: period_start&.to_date&.to_s, to: Time.current.in_time_zone(TZ).to_date.to_s, tz: TZ }
    end

    def streak_payload
      {
        current: user.current_streak,
        longest: user.longest_streak,
        freezes_available: user.streak_freezes_available,
        last_activity_date: user.last_activity_date&.to_s,
        status: streak_active? ? "active" : "broken"
      }
    end

    def streak_active?
      date = user.last_activity_date
      date.present? && date >= Date.current - 1
    end

    # Mapa esparso data(local) -> contagem dos ultimos 84 dias, somando XP e aulas
    # concluidas. Agrupamento no fuso local (o heatmap espera dias de Sao_Paulo).
    def activity_payload
      start = ACTIVITY_DAYS.days.ago.in_time_zone(TZ).beginning_of_day
      merged = Hash.new(0)
      group_by_local_day(user.xp_events.where(created_at: start..), :created_at)
        .each { |day, count| merged[day] += count }
      lessons = user.lesson_progress.where.not(completed_at: nil).where(completed_at: start..)
      group_by_local_day(lessons, :completed_at).each { |day, count| merged[day] += count }
      merged
    end

    # created_at/completed_at sao timestamps sem fuso gravados em UTC: reinterpreta
    # como UTC e converte para America/Sao_Paulo antes de extrair a data local.
    def group_by_local_day(relation, column)
      sql = "DATE(#{column} AT TIME ZONE 'UTC' AT TIME ZONE '#{TZ}')"
      relation.group(Arel.sql(sql)).count.transform_keys(&:to_s)
    end

    def lessons_payload
      completed = user.lesson_progress.where(status: :completed)
      in_period = period_start ? completed.where(completed_at: period_start..).count : completed.count
      { completed_total: completed.count, completed_in_period: in_period }
    end

    def xp_payload
      total = user.total_xp
      in_period = period_start ? user.xp_events.where(created_at: period_start..).sum(:points) : total
      previous = period_start ? user.xp_events.where(created_at: previous_start...period_start).sum(:points) : 0
      { total: total, in_period: in_period, previous_period: previous, delta_pct: delta_pct(in_period, previous) }
    end

    def delta_pct(current, previous)
      return nil if previous.zero?

      (((current - previous).to_f / previous) * 100).round
    end

    def quizzes_payload
      scope = period_start ? user.quiz_attempts.where(submitted_at: period_start..) : user.quiz_attempts
      attempts = scope.count
      passed = scope.where(passed: true).count
      { attempts_in_period: attempts, pass_rate: rate(passed, attempts), by_path: quizzes_by_path(scope) }
    end

    def rate(numerator, denominator)
      return nil if denominator.zero?

      (numerator.to_f / denominator).round(2)
    end

    def quizzes_by_path(scope)
      scope.joins(quiz: { lesson: :learning_paths })
           .group("learning_paths.slug", "learning_paths.title")
           .pluck("learning_paths.slug", "learning_paths.title", Arel.sql("COUNT(*)"),
                  Arel.sql("SUM(CASE WHEN quiz_attempts.passed THEN 1 ELSE 0 END)"))
           .map do |slug, title, total, passed|
        { slug: slug, title: title, attempts: total,
          pass_rate: rate(passed.to_i, total) }
      end
    end

    def paths_payload
      summaries = Learning::EnrollmentProgressSummary.for(user, enrolled_paths, with_lessons: false)
      enrolled_paths.map do |path|
        data = summaries[path.id] || {}
        {
          slug: path.slug, title: path.title,
          total: data[:total] || 0, completed: data[:completed] || 0,
          percentage: data[:percentage] || 0, next_lesson: data[:next_lesson]
        }
      end
    end

    def enrolled_paths
      @enrolled_paths ||= LearningPath.where(id: user.enrollments.select(:learning_path_id)).to_a
    end

    def certifications_payload
      pursued_certifications.map do |cert|
        progress = Learning::ProgressCalculator.call(user, cert.required_path)
        {
          slug: cert.slug, title: cert.title, percentage: progress[:percentage],
          missing_count: progress[:total] - progress[:completed], eligible: progress[:completed_path]
        }
      end
    end

    def pursued_certifications
      Certification.published
                   .where.not(required_path_id: nil)
                   .where(required_path_id: user.enrollments.select(:learning_path_id))
                   .limit(MAX_CERTIFICATIONS)
                   .to_a
    end

    def ranking_payload
      my_xp = user.total_xp
      total_users = User.where.not(confirmed_at: nil).count
      return empty_ranking(total_users) if my_xp.zero?

      rank = users_with_more_xp(my_xp) + 1
      {
        rank: rank, total_xp: my_xp, level: my_xp / 1000, total_users: total_users,
        percentile: percentile(rank, total_users), top_percent: (rank.to_f / total_users * 100).round(1)
      }
    end

    def users_with_more_xp(my_xp)
      User.where.not(confirmed_at: nil)
          .joins(:xp_events)
          .group("users.id")
          .having("SUM(xp_events.points) > ?", my_xp)
          .count.size
    end

    def empty_ranking(total_users)
      { rank: nil, total_xp: 0, level: 0, total_users: total_users, percentile: 0, top_percent: 100 }
    end

    def percentile(rank, total_users)
      return 0 if total_users.zero?

      [((1.0 - (rank.to_f / total_users)) * 100).round(1), 0.1].max
    end

    def next_step_payload
      hero = Learning::RecommendationService.call(user)[:hero]
      return nil unless hero

      { type: "path", slug: hero[:slug], title: hero[:title], reason: hero[:reason] }
    end
  end
end
