# frozen_string_literal: true

module Assessment
  class QuizGrader
    attr_reader :quiz_attempt

    def initialize(quiz_attempt)
      @quiz_attempt = quiz_attempt
    end

    def call
      correct_count = quiz_attempt.answers.joins(:choice).where(choices: { correct: true }).count
      total_count = quiz_attempt.quiz.questions.count

      return { score: 0, passed: false, correct: 0, total: 0 } if total_count.zero?

      score = ((correct_count.to_f / total_count) * 100).round
      passed = score >= quiz_attempt.quiz.passing_score

      quiz_attempt.update!(
        score: score,
        passed: passed,
        submitted_at: Time.current
      )

      if passed
        grant_xp(quiz_attempt.user, quiz_attempt)
        mark_lesson_progress(quiz_attempt)
      end

      { score: score, passed: passed, correct: correct_count, total: total_count }
    end

    def self.call(quiz_attempt)
      new(quiz_attempt).call
    end

    private

    def grant_xp(user, attempt)
      XpGrantJob.perform_later(
        user.id, :quiz_pass, 50,
        source_type: "QuizAttempt", source_id: attempt.id
      )
    end

    def mark_lesson_progress(attempt)
      lesson = attempt.quiz.lesson
      progress = LessonProgress.find_or_initialize_by(user: attempt.user, lesson: lesson)
      progress.update!(status: :completed, completed_at: Time.current) unless progress.completed?
    end
  end
end
