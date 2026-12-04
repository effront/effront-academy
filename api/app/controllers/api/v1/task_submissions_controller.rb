# frozen_string_literal: true

module Api
  module V1
    class TaskSubmissionsController < BaseController
      def submit
        lesson = Lesson.find_by!(hashid: params.expect(:hashid))
        version = lesson.current_version
        fm = version&.front_matter || {}

        unless fm["room_mode"]
          return render json: { error: { code: "NOT_ROOM", message: "Esta aula nao e uma room" } },
                        status: :unprocessable_content
        end

        task_id = params[:task_id]
        question_id = params[:question_id]
        answer = params[:answer]

        question = find_question(fm, task_id, question_id)
        unless question
          return render json: { error: { code: "QUESTION_NOT_FOUND", message: "Questao nao encontrada" } },
                        status: :not_found
        end

        correct = check_answer(question, answer)

        submission = TaskSubmission.find_or_initialize_by(
          user: current_user,
          lesson: lesson,
          question_id: question_id
        )
        submission.assign_attributes(
          task_id: task_id,
          submitted_answer: question["type"] == "flag" ? "[REDACTED]" : answer,
          correct: correct,
          answered_at: Time.current
        )
        submission.save!

        # Auto-complete lesson if all questions correct
        maybe_complete_room(lesson, fm)

        render json: { correct: correct, task_id: task_id, question_id: question_id }
      end

      def progress
        lesson = Lesson.find_by!(hashid: params.expect(:hashid))
        fm = lesson.current_version&.front_matter || {}

        return render json: { room_mode: false } unless fm["room_mode"]

        tasks = build_task_progress(lesson, fm)
        render json: {
          room_mode: true,
          total_questions: tasks.sum { |t| t[:questions].size },
          correct_count: tasks.sum { |t| t[:questions].count { |q| q[:correct] } },
          tasks: tasks
        }
      end

      private

      def build_task_progress(lesson, fm)
        submissions = current_user.task_submissions.for_lesson(lesson.id).index_by(&:question_id)
        (fm["tasks"] || []).map do |task|
          questions = (task["questions"] || []).map do |q|
            sub = submissions[q["id"]]
            { id: q["id"], correct: sub&.correct || false, answered: sub.present? }
          end
          { id: task["id"], title: task["title"], questions: questions }
        end
      end

      def find_question(fm, task_id, question_id)
        task = (fm["tasks"] || []).find { |t| t["id"] == task_id }
        return nil unless task

        (task["questions"] || []).find { |q| q["id"] == question_id }
      end

      def check_answer(question, answer)
        return true if question["type"] == "no_answer"
        return false if answer.blank?

        expected_hash = question["answer_hash"]
        return false if expected_hash.blank?

        normalized = answer.strip.downcase
        computed = Digest::SHA256.hexdigest(normalized)
        computed == expected_hash
      end

      def maybe_complete_room(lesson, fm)
        all_questions = (fm["tasks"] || []).flat_map { |t| t["questions"] || [] }
        total = all_questions.size
        return if total.zero?

        correct_count = current_user.task_submissions.for_lesson(lesson.id).correct_only.count
        return unless correct_count >= total

        progress = LessonProgress.find_or_initialize_by(user: current_user, lesson: lesson)
        return if progress.completed?

        progress.update!(
          status: :completed,
          completed_at: Time.current,
          lesson_version: lesson.current_version
        )

        XpGrantJob.perform_later(current_user.id, :room_complete, 50,
                                 source_type: "Lesson", source_id: lesson.id)
      end
    end
  end
end
