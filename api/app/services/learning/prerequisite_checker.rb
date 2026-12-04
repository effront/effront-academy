# frozen_string_literal: true

module Learning
  class PrerequisiteChecker
    Result = Struct.new(:met, :missing, keyword_init: true)

    attr_reader :user, :lesson

    def initialize(user:, lesson:)
      @user = user
      @lesson = lesson
    end

    def call
      prereqs = lesson.prerequisites.includes(:required_lesson)
      return Result.new(met: true, missing: []) if prereqs.empty?

      completed_ids = user.lesson_progress
                          .where(status: :completed)
                          .pluck(:lesson_id)
                          .to_set

      missing = prereqs.reject { |p| completed_ids.include?(p.required_lesson_id) }
                       .map(&:required_lesson)

      Result.new(met: missing.empty?, missing: missing)
    end

    def self.call(user:, lesson:)
      new(user: user, lesson: lesson).call
    end

    # Convenience shorthand
    def self.met?(user:, lesson:)
      call(user: user, lesson: lesson).met
    end
  end
end
