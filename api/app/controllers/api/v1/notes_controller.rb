# frozen_string_literal: true

module Api
  module V1
    class NotesController < BaseController
      TZ = "America/Sao_Paulo"

      def index
        authorize Note
        render json: NoteBlueprint.render(filtered_notes)
      end

      def show
        note = owned_note
        render json: NoteBlueprint.render(note)
      end

      def create
        authorize Note
        note = current_user.notes.new(note_attributes)
        note.save!
        render json: NoteBlueprint.render(note), status: :created
      end

      def update
        note = owned_note
        note.update!(note_attributes)
        render json: NoteBlueprint.render(note)
      end

      def destroy
        note = owned_note
        note.destroy!
        head :no_content
      end

      # Backlinks de uma nota: notas do usuario que apontam para ela.
      def backlinks
        note = current_user.notes.find_by_hashid!(params[:id])
        authorize note, :show?
        render json: BacklinkBlueprint.render(Note.backlinks_for(current_user, "Note", note.id))
      end

      # Backlinks de uma aula: notas do usuario que apontam para a aula.
      def lesson_backlinks
        lesson = Lesson.find_by_hashid!(params[:hashid])
        render json: BacklinkBlueprint.render(Note.backlinks_for(current_user, "Lesson", lesson.id))
      end

      # Autocomplete de wikilink: notas do usuario e aulas por titulo/slug.
      def suggest
        authorize Note, :index?
        render json: { notes: suggest_notes, lessons: suggest_lessons }
      end

      # Resolve um alvo de wikilink ([[texto]]) para navegacao inline no front:
      # retorna o tipo e o hashid (slug para aula), ou null quando nao resolve.
      def resolve
        authorize Note, :index?
        target = Note.resolve_target(current_user, params[:target])
        return render json: nil.to_json if target.nil?

        render json: resolve_payload(target)
      end

      # A daily (kind=daily) do usuario na data informada (ou hoje em SP), ou null.
      def daily
        authorize Note, :index?
        note = current_user.notes.daily.find_by(note_date: resolve_date)
        return render json: nil.to_json if note.nil?

        render json: NoteBlueprint.render(note)
      end

      # Upsert da daily respeitando o unico parcial [user_id, note_date] where kind=daily.
      def upsert_daily
        note = current_user.notes.find_or_initialize_by(kind: :daily, note_date: resolve_date)
        authorize note, :update?
        created = note.new_record?
        note.assign_attributes(upsert_attributes)
        note.save!
        render json: NoteBlueprint.render(note), status: created ? :created : :ok
      end

      def archive
        note = owned_note
        note.update!(archived_at: Time.current)
        render json: NoteBlueprint.render(note)
      end

      def unarchive
        note = owned_note
        note.update!(archived_at: nil)
        render json: NoteBlueprint.render(note)
      end

      # Export simples em markdown das notas do usuario (sem arquivadas).
      def export
        authorize Note, :index?
        render plain: build_markdown(export_scope), content_type: "text/markdown"
      end

      # Conveniencia: a nota de aula (kind=lesson_note) do usuario para a aula.
      def for_lesson
        lesson = Lesson.find_by_hashid!(params[:hashid])
        note = current_user.notes.lesson_note.find_by(lesson: lesson)
        return render json: nil.to_json if note.nil?

        authorize note, :show?
        render json: NoteBlueprint.render(note)
      end

      # Cria ou atualiza a unica nota de aula do usuario (respeita o indice unico parcial).
      def upsert_for_lesson
        lesson = Lesson.find_by_hashid!(params[:hashid])
        note = current_user.notes.find_or_initialize_by(lesson: lesson, kind: :lesson_note)
        authorize note, :update?
        created = note.new_record?
        note.assign_attributes(upsert_attributes)
        note.save!
        render json: NoteBlueprint.render(note), status: created ? :created : :ok
      end

      private

      def owned_note
        note = current_user.notes.find_by_hashid!(params[:id])
        authorize note
        note
      end

      def filtered_notes
        notes = base_scope
        notes = notes.where(kind: params[:kind]) if params[:kind].present?
        notes = notes.where(lesson_id: resolve_lesson_id(params[:lesson])) if params[:lesson].present?
        notes = notes.where(note_date: params[:date]) if params[:date].present?
        notes = notes.where("tags @> ?", [params[:tag]].to_json) if params[:tag].present?
        notes = notes.search(params[:q]) if params[:q].present?
        ordered(notes)
      end

      def base_scope
        archived_param? ? current_user.notes.archived : current_user.notes.active
      end

      def archived_param?
        ActiveModel::Type::Boolean.new.cast(params[:archived])
      end

      def ordered(notes)
        return notes.order(note_date: :desc) if params[:kind] == "daily"

        notes.order(updated_at: :desc)
      end

      def suggest_notes
        scope = current_user.notes.active.where.not(title: [nil, ""])
        scope = scope.where("title ILIKE ?", "%#{params[:q]}%") if params[:q].present?
        scope.order(updated_at: :desc).limit(8).map do |note|
          { hashid: note.hashid, title: note.title, kind: note.kind }
        end
      end

      def suggest_lessons
        scope = Lesson.published
        scope = scope.where("title ILIKE :q OR slug ILIKE :q", q: "%#{params[:q]}%") if params[:q].present?
        scope.order(:title).limit(8).map do |lesson|
          { hashid: lesson.hashid, title: lesson.title, slug: lesson.slug }
        end
      end

      def export_scope
        scope = current_user.notes.active
        scope = scope.where(kind: params[:kind]) if params[:kind].present?
        scope = scope.where("EXTRACT(YEAR FROM note_date) = ?", params[:year].to_i) if params[:year].present?
        scope.order(:note_date, :created_at)
      end

      def build_markdown(notes)
        notes.map { |note| note_to_markdown(note) }.join("\n\n---\n\n")
      end

      def note_to_markdown(note)
        heading = note.title.presence || note.note_date&.to_s || "Nota"
        "# #{heading}\n\n#{note.body_raw}"
      end

      def resolve_date
        raw = params[:date]
        raw.present? ? Date.parse(raw) : Time.current.in_time_zone(TZ).to_date
      rescue ArgumentError
        Time.current.in_time_zone(TZ).to_date
      end

      def note_attributes
        attrs = permitted_params.to_h.symbolize_keys
        lesson_hashid = attrs.delete(:lesson_hashid)
        attrs[:lesson_id] = resolve_lesson_id(lesson_hashid) if lesson_hashid.present?
        attrs
      end

      # A nota de aula/diario sao endpoints de conveniencia: o corpo vem no nivel raiz
      # ({ body_raw, title }), sem o wrapper "note" dos recursos genericos.
      def upsert_attributes
        params.permit(:title, :body_raw)
      end

      def permitted_params
        params.expect(note: [:title, :body_raw, :kind, :note_date, :lesson_hashid, { tags: [] }])
      end

      def resolve_lesson_id(hashid)
        Lesson.find_by_hashid!(hashid).id
      end

      def resolve_payload(target)
        return { type: "note", hashid: target.hashid } if target.is_a?(Note)

        { type: "lesson", hashid: target.hashid, slug: target.slug }
      end
    end
  end
end
