# frozen_string_literal: true

class LessonBlueprint < Blueprinter::Base
  identifier :hashid

  # Strips answer_hash from front_matter tasks to prevent offline cracking
  def self.strip_answer_hashes(fm)
    return fm unless fm["tasks"].is_a?(Array)

    fm.merge(
      "tasks" => fm["tasks"].map do |task|
        next task unless task["questions"].is_a?(Array)

        task.merge(
          "questions" => task["questions"].map { |q| q.except("answer_hash") }
        )
      end
    )
  end

  fields :slug, :title, :duration_minutes, :xp, :lab_type
  field :access_level, name: :access_level
  field :status, name: :status
  field :has_content do |lesson|
    lesson.current_version&.content_html.present?
  end

  field :course_module do |lesson|
    cm = lesson.course_module
    cm ? { hashid: cm.hashid, title: cm.title, slug: cm.slug } : nil
  end

  view :detail do
    field :content_html do |_lesson, options|
      options[:lesson_version]&.content_html
    end
    field :front_matter do |_lesson, options|
      fm = options[:lesson_version]&.front_matter
      next fm unless fm.is_a?(Hash)

      strip_answer_hashes(fm)
    end
    field :learning_path do |lesson, options|
      lp = lesson.learning_paths.find_by(slug: options[:path_slug]) if options[:path_slug].present?
      lp ||= lesson.learning_paths.first
      lp ? { hashid: lp.hashid, title: lp.title, slug: lp.slug } : nil
    end
    field :room_mode do |_lesson, options|
      fm = options[:lesson_version]&.front_matter || {}
      fm["room_mode"] == true
    end
    field :tasks do |_lesson, options|
      fm = options[:lesson_version]&.front_matter || {}
      next nil unless fm["room_mode"]

      (fm["tasks"] || []).map do |task|
        {
          id: task["id"],
          title: task["title"],
          questions: (task["questions"] || []).map do |q|
            out = { id: q["id"], text: q["text"], type: q["type"] }
            out[:hint] = q["hint"] if q["hint"].present?
            out
          end
        }
      end
    end
  end
end
