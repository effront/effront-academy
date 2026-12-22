# frozen_string_literal: true

module Learning
  # Motor de recomendacao heuristico, baseado no progresso do usuario sobre as
  # trilhas publicadas, prioriza retomar o que ja foi iniciado e sugere o
  # proximo passo coerente com o nivel atual. Heuristica simples, porem funcional.
  class RecommendationService
    FOCUS_LABELS = {
      "foundational" => "Fundamentos",
      "easy" => "Iniciante",
      "medium" => "Intermediário",
      "hard" => "Avançado",
      "master" => "Mestre"
    }.freeze

    ROLE_KEYWORDS = {
      "web" => "Pentest Web",
      "red" => "Red Team",
      "dfir" => "Blue Team",
      "blue" => "Blue Team",
      "crypto" => "Criptografia",
      "fundamentos" => "Fundamentos",
      "pentest" => "Pentest"
    }.freeze

    def self.call(user)
      new(user).call
    end

    def initialize(user)
      @user = user
    end

    def call
      paths = LearningPath.published.to_a
      progress = progress_by_path(paths)
      ranked = rank_candidates(paths, progress)

      hero = ranked.first
      recommended = ranked.drop(1).first(4)

      {
        hero: hero && hero_json(hero, progress),
        recommended: recommended.map { |p| recommended_json(p, progress) },
        stats: stats_json
      }
    end

    private

    attr_reader :user

    def progress_by_path(paths)
      completed_ids = user.lesson_progress.where(status: :completed).pluck(:lesson_id).to_set
      paths.index_with do |path|
        lesson_ids = path.path_items.pluck(:lesson_id)
        total = lesson_ids.size
        done = lesson_ids.count { |id| completed_ids.include?(id) }
        pct = total.positive? ? (done * 100.0 / total).round : 0
        { total: total, completed: done, percentage: pct }
      end
    end

    def rank_candidates(paths, progress)
      candidates = paths.reject { |p| progress[p][:percentage] >= 100 }
      candidates.sort_by { |p| [-engagement(progress[p]), p.position] }
    end

    def engagement(info)
      pct = info[:percentage]
      return 50 if pct.zero?

      pct
    end

    def hero_json(path, progress)
      info = progress[path]
      base = recommended_json(path, progress)
      base.merge(reason: hero_reason(info)).except(:tag_role)
    end

    def recommended_json(path, progress)
      info = progress[path]
      {
        slug: path.slug,
        title: path.title,
        reason: recommend_reason(info),
        eta: eta_for(path),
        difficulty: path.difficulty,
        focus: FOCUS_LABELS.fetch(path.difficulty, "Geral"),
        tag_role: role_for(path),
        xp_reward: path_xp(path)
      }
    end

    def hero_reason(info)
      return "Comece sua jornada por aqui, o ponto de partida recomendado." if info[:percentage].zero?

      "Você já avançou #{info[:percentage]}% nesta trilha, continue de onde parou."
    end

    def recommend_reason(info)
      return "Próximo passo coerente com o seu nível atual." if info[:percentage].zero?

      "Você está em #{info[:percentage]}%, falta pouco para concluir."
    end

    def eta_for(path)
      hours = path.estimated_hours
      hours.present? ? "#{hours}h" : nil
    end

    def role_for(path)
      slug = path.slug.to_s
      ROLE_KEYWORDS.each do |keyword, label|
        return label if slug.include?(keyword)
      end
      "Geral"
    end

    def path_xp(path)
      path.lessons.sum(:xp)
    end

    def stats_json
      total_xp = user.total_xp
      rank = Learning::RankService.for_xp(total_xp)
      {
        rank: rank[:rank],
        next_rank: rank[:next_rank],
        total_xp: total_xp,
        solve_streak: user.current_streak
      }
    end
  end
end
