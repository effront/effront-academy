# frozen_string_literal: true

module Learning
  class ProgressCalculator
    attr_reader :user, :learning_path

    def initialize(user, learning_path)
      @user = user
      @learning_path = learning_path
    end

    def call
      lessons = learning_path.lessons.joins(:path_items).order("path_items.position")
      total = lessons.count
      return { total: 0, completed: 0, percentage: 0, lessons: [] } if total.zero?

      progress_map = user.lesson_progress
                         .where(lesson_id: lessons.select(:id))
                         .index_by(&:lesson_id)

      completed_count = progress_map.values.count(&:completed?)

      percentage = ((completed_count.to_f / total) * 100).round

      lesson_details = lessons.map do |lesson|
        lp = progress_map[lesson.id]
        {
          lesson_id: lesson.hashid,
          lesson_title: lesson.title,
          status: lp&.status || "not_started",
          completed_at: lp&.completed_at
        }
      end

      {
        total: total,
        completed: completed_count,
        in_progress: progress_map.values.count { |p| p.status == "in_progress" },
        percentage: percentage,
        completed_path: completed_count == total,
        lessons: lesson_details
      }
    end

    def self.call(user, learning_path)
      new(user, learning_path).call
    end
  end
end
