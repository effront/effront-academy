# frozen_string_literal: true

module Learning
  # Monta o grafo de conhecimento do aluno em poucas queries (sem N+1): nos de
  # modulos, aulas (coloridas por estagio de dominio) e notas do usuario, mais as
  # arestas de conteudo (modulo->aula, pre-requisito, sequencia de trilha) e do
  # aluno (wikilinks entre notas/aulas). Molde de agregacao do Learning::ProgressSummary.
  class KnowledgeGraph
    def self.call(user)
      new(user).call
    end

    def initialize(user)
      @user = user
    end

    def call
      { nodes: nodes, edges: edges }
    end

    private

    attr_reader :user

    def nodes
      module_nodes + lesson_nodes + note_nodes
    end

    def edges
      module_lesson_edges + prerequisite_edges + path_sequence_edges + wikilink_edges
    end

    # --- colecoes memoizadas (uma query cada) ---

    def modules
      @modules ||= CourseModule.all.to_a
    end

    def lessons
      @lessons ||= Lesson.where(status: :published).to_a
    end

    def user_notes
      @user_notes ||= user.notes.active.to_a
    end

    def lesson_id_set
      @lesson_id_set ||= lessons.to_set(&:id)
    end

    def note_id_set
      @note_id_set ||= user_notes.to_set(&:id)
    end

    def progress_map
      @progress_map ||= user.lesson_progress.pluck(:lesson_id, :status).to_h
    end

    def passed_lesson_ids
      @passed_lesson_ids ||= QuizAttempt.where(user: user, passed: true)
                                        .joins(:quiz).distinct.pluck("quizzes.lesson_id").to_set
    end

    # --- nos ---

    def module_nodes
      modules.map { |mod| { id: "module-#{mod.id}", type: "module", label: mod.title } }
    end

    def lesson_nodes
      lessons.map do |lesson|
        { id: "lesson-#{lesson.id}", type: "lesson", label: lesson.title,
          hashid: lesson.hashid, slug: lesson.slug, stage: stage_for(lesson.id) }
      end
    end

    def note_nodes
      user_notes.map do |note|
        { id: "note-#{note.id}", type: "note", label: note_label(note),
          hashid: note.hashid, kind: note.kind }
      end
    end

    def note_label(note)
      note.title.presence || note.note_date&.to_s || "Nota"
    end

    # progress_map guarda o rotulo do enum (not_started/in_progress/completed).
    # Uma aula concluida com quiz aprovado vira "mastered".
    def stage_for(lesson_id)
      status = progress_map[lesson_id]
      return "not_started" if status.blank?
      return mastered_or_completed(lesson_id) if status == "completed"

      status
    end

    def mastered_or_completed(lesson_id)
      passed_lesson_ids.include?(lesson_id) ? "mastered" : "completed"
    end

    # --- arestas ---

    def module_lesson_edges
      lessons.map do |lesson|
        { from: "module-#{lesson.course_module_id}", to: "lesson-#{lesson.id}", type: "module_lesson" }
      end
    end

    def prerequisite_edges
      Prerequisite.where(lesson_id: lesson_id_set.to_a, required_lesson_id: lesson_id_set.to_a)
                  .pluck(:required_lesson_id, :lesson_id)
                  .map { |req, les| { from: "lesson-#{req}", to: "lesson-#{les}", type: "prerequisite" } }
    end

    def path_sequence_edges
      PathItem.where(lesson_id: lesson_id_set.to_a).order(:learning_path_id, :position)
              .pluck(:learning_path_id, :lesson_id)
              .group_by(&:first)
              .flat_map { |_path_id, rows| consecutive_edges(rows.map(&:last)) }
    end

    def consecutive_edges(ids)
      ids.each_cons(2).map do |from_id, to_id|
        { from: "lesson-#{from_id}", to: "lesson-#{to_id}", type: "path_sequence" }
      end
    end

    def wikilink_edges
      NoteLink.where(source_note_id: note_id_set.to_a)
              .pluck(:source_note_id, :target_type, :target_id)
              .filter_map { |src, type, tgt| wikilink_edge(src, type, tgt) }
    end

    def wikilink_edge(source_id, target_type, target_id)
      target_node = resolve_target_node(target_type, target_id)
      return nil unless target_node

      { from: "note-#{source_id}", to: target_node, type: "wikilink" }
    end

    def resolve_target_node(target_type, target_id)
      return "note-#{target_id}" if target_type == "Note" && note_id_set.include?(target_id)
      return "lesson-#{target_id}" if target_type == "Lesson" && lesson_id_set.include?(target_id)

      nil
    end
  end
end
