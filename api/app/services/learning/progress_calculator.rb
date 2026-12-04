# frozen_string_literal: true

module Learning
  class ProgressCalculator
    attr_reader :user, :learning_path

    def initialize(user, learning_path)
      @user = user
      @learning_path = learning_path
    end

    def call
      lessons = learning_path.lessons
      total = lessons.count
      return { total: 0, completed: 0, percentage: 0 } if total.zero?

      completed = user.lesson_progress
                      .where(lesson_id: lessons.select(:id))
                      .where(status: :completed)
                      .count

      percentage = ((completed.to_f / total) * 100).round

      {
        total: total,
        completed: completed,
        in_progress: user.lesson_progress.where(lesson_id: lessons.select(:id), status: :in_progress).count,
        percentage: percentage,
        completed_path: completed == total
      }
    end

    def self.call(user, learning_path)
      new(user, learning_path).call
    end
  end
end
