# frozen_string_literal: true

# Remove 6 aulas que nasceram como stubs vazios (metadados sem LessonVersion de
# conteudo) e que duplicam aulas canonicas ja preenchidas na mesma trilha
# (red-team-fundamentals). Guardada: so apaga se continuar vazia, sem progresso
# de aluno nem submissao, e se a canonica tiver conteudo. Idempotente (no-op se
# a aula ja nao existe). Roda no deploy antes do db:seed, que ja nao as recria.
class RemoveEmptyDuplicateLessons < ActiveRecord::Migration[8.1]
  DUPES = {
    "escalacao-privilegios-linux" => "linux-privilege-escalation",
    "escalacao-privilegios-windows" => "windows-privilege-escalation",
    "pivoting-tunneling" => "pivoting-movimento-lateral",
    "movimentacao-lateral" => "pivoting-movimento-lateral",
    "persistencia-linux" => "pos-exploracao-persistencia",
    "persistencia-windows" => "pos-exploracao-persistencia"
  }.freeze

  def up
    DUPES.each do |dup_slug, canon_slug|
      dup = Lesson.find_by(slug: dup_slug)
      next unless dup

      next if published_html_len(dup) >= 50
      next if LessonProgress.exists?(lesson_id: dup.id)
      next if TaskSubmission.exists?(lesson_id: dup.id)

      canon = Lesson.find_by(slug: canon_slug)
      next unless canon && published_html_len(canon) >= 50

      dup.destroy! # dependent: :destroy cuida de versions/path_items/etc
      say "Removida aula duplicada vazia: #{dup_slug} (canonica: #{canon_slug})"
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Eram stubs vazios sem conteudo nem progresso"
  end

  private

  def published_html_len(lesson)
    v = lesson.lesson_versions.where(status: :published).order(created_at: :desc).first
    v&.content_html.to_s.length.to_i
  end
end
