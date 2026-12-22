# frozen_string_literal: true

module Learning
  # Calcula, em poucas queries, o progresso agregado (total/concluidas/%, proxima
  # aula e opcionalmente as aulas concluidas) de varias trilhas de uma vez,
  # evitando o N+1 de pedir o progresso por trilha.
  class EnrollmentProgressSummary
    def self.for(user, learning_paths, with_lessons: false)
      new(user, learning_paths, with_lessons: with_lessons).call
    end

    def initialize(user, learning_paths, with_lessons: false)
      @user = user
      @learning_paths = learning_paths
      @with_lessons = with_lessons
    end

    def call
      path_ids = @learning_paths.map(&:id).uniq
      return {} if path_ids.empty?

      @lessons_by_path = lessons_by_path_for(path_ids)
      @completed = completed_map(@lessons_by_path.values.flatten.pluck(:id).uniq)

      @learning_paths.to_h { |path| [path.id, summary_for(@lessons_by_path[path.id] || [])] }
    end

    private

    # { path_id => [{ id:, title: }, ...] } em ordem de posicao, numa query.
    # hashid nao e coluna (e computado), entao plucamos so id/title.
    def lessons_by_path_for(path_ids)
      PathItem.where(learning_path_id: path_ids)
              .joins(:lesson)
              .order(:position)
              .pluck(:learning_path_id, "lessons.id", "lessons.title")
              .each_with_object({}) do |(path_id, id, title), acc|
        (acc[path_id] ||= []) << { id: id, title: title }
      end
    end

    # { lesson_id => completed_at } das aulas concluidas pelo usuario, numa query.
    def completed_map(lesson_ids)
      return {} if lesson_ids.empty?

      @user.lesson_progress
           .where(status: :completed, lesson_id: lesson_ids)
           .pluck(:lesson_id, :completed_at)
           .to_h
    end

    def summary_for(lessons)
      total = lessons.size
      return empty_summary if total.zero?

      done = lessons.count { |l| @completed.key?(l[:id]) }
      {
        total: total,
        completed: done,
        percentage: ((done.to_f / total) * 100).round,
        next_lesson: next_lesson_for(lessons),
        completed_lessons: @with_lessons ? completed_lessons_for(lessons) : nil
      }
    end

    def empty_summary
      { total: 0, completed: 0, percentage: 0, next_lesson: nil, completed_lessons: @with_lessons ? [] : nil }
    end

    def next_lesson_for(lessons)
      nxt = lessons.find { |l| !@completed.key?(l[:id]) }
      return nil unless nxt

      # hashid computado so da proxima aula (1 por trilha), sem query extra.
      { hashid: Lesson.new(id: nxt[:id]).hashid, title: nxt[:title] }
    end

    def completed_lessons_for(lessons)
      lessons.filter_map do |lesson|
        at = @completed[lesson[:id]]
        next unless at

        { hashid: Lesson.new(id: lesson[:id]).hashid, title: lesson[:title], completed_at: at }
      end.sort_by { |item| item[:completed_at] }.reverse
    end
  end
end
