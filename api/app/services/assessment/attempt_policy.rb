# frozen_string_literal: true

module Assessment
  class AttemptPolicy
    MAX_ATTEMPTS = 3
    COOLDOWN_MINUTES = 30

    attr_reader :user, :quiz

    def initialize(user:, quiz:)
      @user = user
      @quiz = quiz
    end

    def can_attempt?
      remaining_attempts.positive? && cooldown_elapsed?
    end

    def remaining_attempts
      used = QuizAttempt.where(user: user, quiz: quiz).count
      [MAX_ATTEMPTS - used, 0].max
    end

    def self.can_attempt?(user:, quiz:)
      new(user: user, quiz: quiz).can_attempt?
    end

    def self.remaining_attempts(user:, quiz:)
      new(user: user, quiz: quiz).remaining_attempts
    end

    private

    def cooldown_elapsed?
      last_attempt = QuizAttempt.where(user: user, quiz: quiz)
                                .order(created_at: :desc)
                                .first

      return true if last_attempt.nil?

      last_attempt.created_at <= COOLDOWN_MINUTES.minutes.ago
    end
  end
end
