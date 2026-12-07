# frozen_string_literal: true

module Learning
  class ProgressRevalidator
    def self.call
      reverted = 0

      LessonProgress.includes(:user, lesson: :course_module).where(status: :completed).find_each do |lp|
        next if lp.lesson.free?
        next if lp.user.admin? || lp.user.editor?
        next if Entitlements::AccessChecker.can_access?(user: lp.user, lesson: lp.lesson)

        XpEvent.where(user: lp.user, source_type: "Lesson", source_id: lp.lesson.id,
                      event_type: :lesson_complete).delete_all

        lp.update_columns(status: "not_started", completed_at: nil)
        reverted += 1
      end

      Certificate.includes(:user, learning_path: { path_items: :lesson }).find_each do |cert|
        path = cert.learning_path
        paid_lessons = path.lessons.where.not(access_level: :free)
        next if paid_lessons.empty?

        unless paid_lessons.all? { |l| Entitlements::AccessChecker.can_access?(user: cert.user, lesson: l) }
          XpEvent.where(user: cert.user, source_type: "LearningPath", source_id: path.id,
                        event_type: :path_complete).delete_all
          cert.destroy!
          reverted += 1
        end
      end

      reverted
    end
  end
end
