# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_30_150000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "answers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "quiz_attempt_id", null: false
    t.uuid "question_id", null: false
    t.uuid "choice_id"
    t.text "text_answer"
    t.boolean "correct", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["choice_id"], name: "index_answers_on_choice_id"
    t.index ["question_id"], name: "index_answers_on_question_id"
    t.index ["quiz_attempt_id"], name: "index_answers_on_quiz_attempt_id"
  end

  create_table "audit_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id"
    t.string "action", null: false
    t.string "auditable_type"
    t.uuid "auditable_id"
    t.jsonb "metadata", default: {}
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["action"], name: "index_audit_events_on_action"
    t.index ["auditable_type", "auditable_id"], name: "index_audit_events_on_auditable_type_and_auditable_id"
    t.index ["created_at"], name: "index_audit_events_on_created_at"
    t.index ["user_id"], name: "index_audit_events_on_user_id"
  end

  create_table "certificates", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "learning_path_id", null: false
    t.string "code", null: false
    t.datetime "issued_at", null: false
    t.string "pdf_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "certification_id"
    t.uuid "exam_attempt_id"
    t.index ["certification_id"], name: "index_certificates_on_certification_id"
    t.index ["code"], name: "index_certificates_on_code", unique: true
    t.index ["exam_attempt_id"], name: "index_certificates_on_exam_attempt_id"
    t.index ["learning_path_id"], name: "index_certificates_on_learning_path_id"
    t.index ["user_id", "certification_id"], name: "idx_certificates_professional_unique", unique: true, where: "(certification_id IS NOT NULL)"
    t.index ["user_id", "learning_path_id"], name: "idx_certificates_trilha_unique", unique: true, where: "(certification_id IS NULL)"
    t.index ["user_id"], name: "index_certificates_on_user_id"
  end

  create_table "certifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.string "abbreviation", null: false
    t.text "description"
    t.uuid "required_path_id"
    t.integer "exam_duration_days", default: 7, null: false
    t.integer "report_deadline_days", default: 7, null: false
    t.integer "passing_score", default: 70, null: false
    t.integer "retake_start_deadline_days", default: 14, null: false
    t.decimal "voucher_price", precision: 8, scale: 2
    t.string "badge_image_url"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "voucher_max_attempts", default: 2, null: false
    t.integer "voucher_validity_days", default: 365, null: false
    t.index ["required_path_id"], name: "index_certifications_on_required_path_id"
    t.index ["slug"], name: "index_certifications_on_slug", unique: true
  end

  create_table "challenge_sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "challenge_id", null: false
    t.integer "status", default: 0, null: false
    t.string "subdomain"
    t.string "url"
    t.string "container_id"
    t.datetime "started_at"
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenge_id"], name: "index_challenge_sessions_on_challenge_id"
    t.index ["user_id", "status"], name: "index_challenge_sessions_on_user_id_and_status"
    t.index ["user_id"], name: "index_challenge_sessions_on_user_id"
  end

  create_table "challenge_solves", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "challenge_id", null: false
    t.datetime "solved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenge_id"], name: "index_challenge_solves_on_challenge_id"
    t.index ["user_id", "challenge_id"], name: "index_challenge_solves_on_user_id_and_challenge_id", unique: true
    t.index ["user_id"], name: "index_challenge_solves_on_user_id"
  end

  create_table "challenges", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.string "category", null: false
    t.string "difficulty", default: "easy", null: false
    t.text "description"
    t.boolean "is_free", default: true, null: false
    t.integer "xp_reward", default: 0, null: false
    t.integer "total_solves", default: 0, null: false
    t.string "image_url"
    t.string "target_url"
    t.integer "status", default: 0, null: false
    t.jsonb "tags", default: [], null: false
    t.jsonb "technologies", default: [], null: false
    t.datetime "released_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "docker_image"
    t.integer "exposed_port"
    t.string "flag_digest"
    t.uuid "content_pack_id"
    t.integer "access_level", default: 0, null: false
    t.index ["category"], name: "index_challenges_on_category"
    t.index ["content_pack_id"], name: "index_challenges_on_content_pack_id"
    t.index ["slug"], name: "index_challenges_on_slug", unique: true
    t.index ["tags"], name: "index_challenges_on_tags", using: :gin
  end

  create_table "choices", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "question_id", null: false
    t.text "body", null: false
    t.boolean "correct", default: false, null: false
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_choices_on_question_id"
  end

  create_table "content_pack_imports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "content_pack_version_id", null: false
    t.integer "status", default: 0, null: false
    t.jsonb "logs", default: [], null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_pack_version_id"], name: "index_content_pack_imports_on_content_pack_version_id"
    t.index ["status"], name: "index_content_pack_imports_on_status"
  end

  create_table "content_pack_keys", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.text "public_key", null: false
    t.string "fingerprint", null: false
    t.string "owner_email"
    t.datetime "revoked_at"
    t.uuid "created_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_content_pack_keys_on_created_by_id"
    t.index ["fingerprint"], name: "index_content_pack_keys_on_fingerprint", unique: true
  end

  create_table "content_pack_versions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "content_pack_id", null: false
    t.string "version", null: false
    t.jsonb "manifest", default: {}, null: false
    t.string "files_digest"
    t.text "signature"
    t.string "signature_algo", default: "ed25519", null: false
    t.uuid "content_pack_key_id"
    t.string "min_platform_version"
    t.integer "api_version"
    t.integer "status", default: 0, null: false
    t.text "error_message"
    t.datetime "verified_at"
    t.datetime "imported_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_pack_id", "version"], name: "index_content_pack_versions_on_content_pack_id_and_version", unique: true
    t.index ["content_pack_key_id"], name: "index_content_pack_versions_on_content_pack_key_id"
    t.index ["status"], name: "index_content_pack_versions_on_status"
  end

  create_table "content_packs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "slug", null: false
    t.string "name", null: false
    t.text "description"
    t.string "author"
    t.integer "access_level", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_content_packs_on_slug", unique: true
    t.index ["status"], name: "index_content_packs_on_status"
  end

  create_table "course_modules", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.text "description"
    t.integer "position", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_course_modules_on_slug", unique: true
  end

  create_table "enrollments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "learning_path_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["learning_path_id"], name: "index_enrollments_on_learning_path_id"
    t.index ["user_id", "learning_path_id"], name: "index_enrollments_on_user_id_and_learning_path_id", unique: true
    t.index ["user_id"], name: "index_enrollments_on_user_id"
  end

  create_table "entitlements", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.integer "tier", default: 0, null: false
    t.datetime "starts_at", null: false
    t.datetime "expires_at"
    t.string "source"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "tier"], name: "index_entitlements_on_user_id_and_tier"
    t.index ["user_id"], name: "index_entitlements_on_user_id"
  end

  create_table "exam_attempts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "certification_id", null: false
    t.uuid "exam_voucher_id", null: false
    t.integer "attempt_number", default: 1, null: false
    t.integer "status", default: 0, null: false
    t.integer "score"
    t.datetime "started_at"
    t.datetime "lab_expires_at"
    t.datetime "report_deadline"
    t.datetime "report_submitted_at"
    t.string "report_url"
    t.text "engagement_letter"
    t.text "instructor_feedback"
    t.uuid "graded_by_id"
    t.datetime "graded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "report_key"
    t.datetime "lab_expiring_reminded_at"
    t.datetime "report_deadline_reminded_at"
    t.index ["certification_id"], name: "index_exam_attempts_on_certification_id"
    t.index ["exam_voucher_id"], name: "index_exam_attempts_on_exam_voucher_id"
    t.index ["graded_by_id"], name: "index_exam_attempts_on_graded_by_id"
    t.index ["user_id", "exam_voucher_id", "attempt_number"], name: "idx_exam_attempts_unique", unique: true
    t.index ["user_id"], name: "index_exam_attempts_on_user_id"
  end

  create_table "exam_environments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "certification_id", null: false
    t.string "name", null: false
    t.string "docker_compose_file", null: false
    t.jsonb "target_apps", default: [], null: false
    t.jsonb "flags", default: [], null: false
    t.integer "ram_limit_mb", default: 4096, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["certification_id"], name: "index_exam_environments_on_certification_id"
  end

  create_table "exam_flags", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "exam_attempt_id", null: false
    t.string "flag_hash", null: false
    t.string "label", null: false
    t.integer "points", default: 10, null: false
    t.integer "order_position", null: false
    t.boolean "submitted", default: false, null: false
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_attempt_id"], name: "index_exam_flags_on_exam_attempt_id"
  end

  create_table "exam_lab_sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "exam_attempt_id", null: false
    t.uuid "exam_environment_id", null: false
    t.string "container_group_id"
    t.string "target_subnet", null: false
    t.jsonb "target_ips", default: {}, null: false
    t.integer "status", default: 0, null: false
    t.datetime "started_at"
    t.datetime "expires_at"
    t.integer "resets_count", default: 0, null: false
    t.integer "max_resets", default: 10, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_attempt_id"], name: "index_exam_lab_sessions_on_exam_attempt_id"
    t.index ["exam_environment_id"], name: "index_exam_lab_sessions_on_exam_environment_id"
  end

  create_table "exam_vouchers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "certification_id", null: false
    t.string "code", null: false
    t.integer "status", default: 0, null: false
    t.integer "max_attempts", default: 2, null: false
    t.integer "attempts_used", default: 0, null: false
    t.string "source", null: false
    t.string "payment_reference"
    t.datetime "purchased_at", null: false
    t.datetime "expires_at", null: false
    t.datetime "redeemed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "expiring_reminded_at"
    t.index ["certification_id"], name: "index_exam_vouchers_on_certification_id"
    t.index ["code"], name: "index_exam_vouchers_on_code", unique: true
    t.index ["user_id"], name: "index_exam_vouchers_on_user_id"
  end

  create_table "import_runs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "git_sha", null: false
    t.integer "status", default: 0, null: false
    t.jsonb "logs", default: []
    t.datetime "started_at"
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["git_sha"], name: "index_import_runs_on_git_sha"
  end

  create_table "invite_codes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "token", null: false
    t.integer "max_uses", default: 1, null: false
    t.integer "uses_count", default: 0, null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token"], name: "index_invite_codes_on_token", unique: true
  end

  create_table "lab_sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "lab_template_id", null: false
    t.uuid "lesson_id"
    t.string "container_id"
    t.string "target_ip"
    t.integer "status", default: 0, null: false
    t.datetime "started_at"
    t.datetime "expires_at"
    t.string "server_region", default: "sa-east-1", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "challenge", default: {}, null: false
    t.index ["created_at"], name: "index_lab_sessions_on_created_at"
    t.index ["expires_at"], name: "index_lab_sessions_on_expires_at"
    t.index ["lab_template_id"], name: "index_lab_sessions_on_lab_template_id"
    t.index ["lesson_id"], name: "index_lab_sessions_on_lesson_id"
    t.index ["user_id", "status"], name: "index_lab_sessions_on_user_id_and_status"
    t.index ["user_id"], name: "index_lab_sessions_on_user_id"
  end

  create_table "lab_templates", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "docker_image", null: false
    t.integer "ram_limit", default: 300, null: false
    t.jsonb "exposed_ports", default: [], null: false
    t.text "description"
    t.string "difficulty", default: "easy", null: false
    t.string "category"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "tags", default: [], null: false
    t.jsonb "technologies", default: [], null: false
    t.integer "xp_reward", default: 0, null: false
    t.integer "total_solves", default: 0, null: false
    t.jsonb "learning_objectives", default: [], null: false
    t.jsonb "lab_info", default: {}, null: false
    t.text "story"
    t.datetime "released_at"
    t.uuid "content_pack_id"
    t.integer "access_level", default: 0, null: false
    t.boolean "read_only", default: true, null: false
    t.jsonb "tmpfs_mounts", default: [], null: false
    t.jsonb "cap_add", default: [], null: false
    t.string "image_digest"
    t.string "attacker_image"
    t.integer "attacker_ram"
    t.string "terminal_box", default: "attacker", null: false
    t.string "shell_user"
    t.boolean "allow_privilege_escalation", default: false, null: false
    t.integer "lab_sessions_count", default: 0, null: false
    t.string "banner"
    t.index ["content_pack_id"], name: "index_lab_templates_on_content_pack_id"
    t.index ["docker_image"], name: "index_lab_templates_on_docker_image", unique: true
    t.index ["released_at"], name: "index_lab_templates_on_released_at"
    t.index ["tags"], name: "index_lab_templates_on_tags", using: :gin
    t.index ["technologies"], name: "index_lab_templates_on_technologies", using: :gin
  end

  create_table "learning_path_versions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "learning_path_id", null: false
    t.jsonb "snapshot", default: {}, null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["learning_path_id", "published_at"], name: "idx_on_learning_path_id_published_at_73f467f47b"
    t.index ["learning_path_id"], name: "index_learning_path_versions_on_learning_path_id"
  end

  create_table "learning_paths", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "slug", null: false
    t.string "title", null: false
    t.text "description"
    t.integer "difficulty", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.integer "estimated_hours"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "position", default: 0, null: false
    t.jsonb "outcomes", default: [], null: false
    t.index ["slug"], name: "index_learning_paths_on_slug", unique: true
  end

  create_table "lesson_progress", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "lesson_id", null: false
    t.uuid "lesson_version_id"
    t.integer "status", default: 0, null: false
    t.datetime "completed_at"
    t.jsonb "checklist_state", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_id"], name: "index_lesson_progress_on_lesson_id"
    t.index ["lesson_version_id"], name: "index_lesson_progress_on_lesson_version_id"
    t.index ["user_id", "lesson_id"], name: "index_lesson_progress_on_user_id_and_lesson_id", unique: true
    t.index ["user_id"], name: "index_lesson_progress_on_user_id"
  end

  create_table "lesson_versions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "lesson_id", null: false
    t.string "git_sha", null: false
    t.string "checksum", null: false
    t.text "content_html", null: false
    t.text "content_raw", null: false
    t.jsonb "front_matter", default: {}
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_id", "git_sha"], name: "index_lesson_versions_on_lesson_id_and_git_sha", unique: true
    t.index ["lesson_id"], name: "index_lesson_versions_on_lesson_id"
  end

  create_table "lessons", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "course_module_id", null: false
    t.string "slug", null: false
    t.string "title", null: false
    t.integer "access_level", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.integer "duration_minutes"
    t.integer "xp", default: 0
    t.string "lab_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "content_pack_id"
    t.index ["content_pack_id"], name: "index_lessons_on_content_pack_id"
    t.index ["course_module_id", "slug"], name: "index_lessons_on_course_module_id_and_slug", unique: true
    t.index ["course_module_id"], name: "index_lessons_on_course_module_id"
  end

  create_table "note_links", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "source_note_id", null: false
    t.string "target_type", null: false
    t.uuid "target_id", null: false
    t.string "raw"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_note_id", "target_type", "target_id"], name: "index_note_links_unique_target", unique: true
    t.index ["source_note_id"], name: "index_note_links_on_source_note_id"
    t.index ["target_type", "target_id"], name: "index_note_links_on_target_type_and_target_id"
  end

  create_table "notes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.integer "kind", default: 0, null: false
    t.uuid "lesson_id"
    t.date "note_date"
    t.string "title"
    t.text "body_raw"
    t.text "body_html"
    t.jsonb "tags", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "archived_at"
    t.index ["tags"], name: "index_notes_on_tags", using: :gin
    t.index ["user_id", "archived_at"], name: "index_notes_on_user_id_and_archived_at"
    t.index ["user_id", "kind"], name: "index_notes_on_user_id_and_kind"
    t.index ["user_id", "lesson_id"], name: "index_notes_on_user_id_and_lesson_id"
    t.index ["user_id", "lesson_id"], name: "index_notes_unique_lesson_note", unique: true, where: "(kind = 0)"
    t.index ["user_id", "note_date"], name: "index_notes_unique_daily", unique: true, where: "(kind = 1)"
  end

  create_table "path_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "learning_path_id", null: false
    t.uuid "lesson_id", null: false
    t.integer "position", null: false
    t.boolean "required", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "phase"
    t.string "group_title"
    t.text "group_description"
    t.index ["learning_path_id", "lesson_id"], name: "index_path_items_on_learning_path_id_and_lesson_id", unique: true
    t.index ["learning_path_id"], name: "index_path_items_on_learning_path_id"
    t.index ["lesson_id"], name: "index_path_items_on_lesson_id"
  end

  create_table "prerequisites", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "lesson_id", null: false
    t.uuid "required_lesson_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_id", "required_lesson_id"], name: "index_prerequisites_on_lesson_id_and_required_lesson_id", unique: true
    t.index ["lesson_id"], name: "index_prerequisites_on_lesson_id"
    t.index ["required_lesson_id"], name: "index_prerequisites_on_required_lesson_id"
  end

  create_table "questions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "quiz_id", null: false
    t.text "body", null: false
    t.integer "question_type", default: 0, null: false
    t.integer "position", null: false
    t.text "explanation"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quiz_id"], name: "index_questions_on_quiz_id"
  end

  create_table "quiz_attempts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "quiz_id", null: false
    t.integer "score"
    t.boolean "passed", default: false, null: false
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quiz_id"], name: "index_quiz_attempts_on_quiz_id"
    t.index ["user_id"], name: "index_quiz_attempts_on_user_id"
  end

  create_table "quizzes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "lesson_id", null: false
    t.integer "version", default: 1, null: false
    t.integer "passing_score", default: 70, null: false
    t.integer "max_attempts", default: 3, null: false
    t.integer "cooldown_hours", default: 24, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lesson_id", "version"], name: "index_quizzes_on_lesson_id_and_version", unique: true
    t.index ["lesson_id"], name: "index_quizzes_on_lesson_id"
  end

  create_table "task_submissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "lesson_id", null: false
    t.string "task_id", null: false
    t.string "question_id", null: false
    t.string "submitted_answer"
    t.boolean "correct", default: false, null: false
    t.datetime "answered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "lesson_id", "question_id"], name: "idx_task_subs_unique", unique: true
    t.index ["user_id", "lesson_id"], name: "index_task_submissions_on_user_id_and_lesson_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "name"
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "unconfirmed_email"
    t.string "username"
    t.string "avatar_url"
    t.text "bio"
    t.string "theme", default: "dark", null: false
    t.string "locale", default: "pt-BR", null: false
    t.boolean "notify_progress", default: false, null: false
    t.boolean "notify_new_content", default: false, null: false
    t.string "vm_region", default: "sa-east-1", null: false
    t.boolean "vm_persistence", default: false, null: false
    t.integer "current_streak", default: 0, null: false
    t.integer "longest_streak", default: 0, null: false
    t.date "last_activity_date"
    t.integer "streak_freezes_available", default: 2, null: false
    t.date "streak_freeze_used_on"
    t.uuid "invite_code_id"
    t.integer "failed_attempts", default: 0, null: false
    t.datetime "locked_at"
    t.string "session_token"
    t.string "github_url"
    t.string "linkedin_url"
    t.string "twitter_url"
    t.string "website_url"
    t.string "youtube_url"
    t.string "reddit_url"
    t.datetime "name_changed_at"
    t.datetime "username_changed_at"
    t.string "hat_color", default: "white", null: false
    t.string "profile_banner", default: "cyber-map", null: false
    t.boolean "show_cert_badges", default: false, null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["invite_code_id"], name: "index_users_on_invite_code_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["session_token"], name: "index_users_on_session_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "vpn_configs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.string "public_key", null: false
    t.text "private_key_encrypted", null: false
    t.string "assigned_ip", null: false
    t.text "config_data", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assigned_ip"], name: "index_vpn_configs_on_assigned_ip", unique: true
    t.index ["user_id"], name: "index_vpn_configs_on_user_id", unique: true
  end

  create_table "waitlist_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", null: false
    t.string "source"
    t.string "experience_level"
    t.integer "status", default: 0, null: false
    t.uuid "invite_code_id"
    t.datetime "invited_at"
    t.datetime "consent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["invite_code_id"], name: "index_waitlist_entries_on_invite_code_id"
    t.index "lower((email)::text)", name: "index_waitlist_entries_on_lower_email", unique: true
    t.index ["status"], name: "index_waitlist_entries_on_status"
  end

  create_table "xp_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.integer "event_type", default: 0, null: false
    t.integer "points", null: false
    t.string "source_type"
    t.uuid "source_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_type", "source_id"], name: "index_xp_events_on_source_type_and_source_id"
    t.index ["user_id", "created_at"], name: "index_xp_events_on_user_id_and_created_at"
    t.index ["user_id", "event_type", "source_type", "source_id"], name: "index_xp_events_unique_per_source", unique: true, where: "((source_type IS NOT NULL) AND (source_id IS NOT NULL))"
    t.index ["user_id"], name: "index_xp_events_on_user_id"
  end

  add_foreign_key "answers", "choices"
  add_foreign_key "answers", "questions"
  add_foreign_key "answers", "quiz_attempts"
  add_foreign_key "audit_events", "users"
  add_foreign_key "certificates", "certifications"
  add_foreign_key "certificates", "exam_attempts"
  add_foreign_key "certificates", "learning_paths"
  add_foreign_key "certificates", "users"
  add_foreign_key "certifications", "learning_paths", column: "required_path_id"
  add_foreign_key "challenge_sessions", "challenges"
  add_foreign_key "challenge_sessions", "users"
  add_foreign_key "challenge_solves", "challenges"
  add_foreign_key "challenge_solves", "users"
  add_foreign_key "challenges", "content_packs", on_delete: :nullify
  add_foreign_key "choices", "questions"
  add_foreign_key "content_pack_imports", "content_pack_versions", on_delete: :cascade
  add_foreign_key "content_pack_keys", "users", column: "created_by_id", on_delete: :nullify
  add_foreign_key "content_pack_versions", "content_pack_keys", on_delete: :restrict
  add_foreign_key "content_pack_versions", "content_packs", on_delete: :cascade
  add_foreign_key "enrollments", "learning_paths"
  add_foreign_key "enrollments", "users"
  add_foreign_key "entitlements", "users"
  add_foreign_key "exam_attempts", "certifications"
  add_foreign_key "exam_attempts", "exam_vouchers"
  add_foreign_key "exam_attempts", "users"
  add_foreign_key "exam_attempts", "users", column: "graded_by_id"
  add_foreign_key "exam_environments", "certifications"
  add_foreign_key "exam_flags", "exam_attempts"
  add_foreign_key "exam_lab_sessions", "exam_attempts"
  add_foreign_key "exam_lab_sessions", "exam_environments"
  add_foreign_key "exam_vouchers", "certifications"
  add_foreign_key "exam_vouchers", "users"
  add_foreign_key "lab_sessions", "lab_templates"
  add_foreign_key "lab_sessions", "lessons"
  add_foreign_key "lab_sessions", "users"
  add_foreign_key "lab_templates", "content_packs", on_delete: :nullify
  add_foreign_key "learning_path_versions", "learning_paths"
  add_foreign_key "lesson_progress", "lesson_versions"
  add_foreign_key "lesson_progress", "lessons"
  add_foreign_key "lesson_progress", "users"
  add_foreign_key "lesson_versions", "lessons"
  add_foreign_key "lessons", "content_packs", on_delete: :nullify
  add_foreign_key "lessons", "course_modules"
  add_foreign_key "note_links", "notes", column: "source_note_id"
  add_foreign_key "notes", "lessons"
  add_foreign_key "notes", "users"
  add_foreign_key "path_items", "learning_paths"
  add_foreign_key "path_items", "lessons"
  add_foreign_key "prerequisites", "lessons"
  add_foreign_key "prerequisites", "lessons", column: "required_lesson_id"
  add_foreign_key "questions", "quizzes"
  add_foreign_key "quiz_attempts", "quizzes"
  add_foreign_key "quiz_attempts", "users"
  add_foreign_key "quizzes", "lessons"
  add_foreign_key "task_submissions", "lessons"
  add_foreign_key "task_submissions", "users"
  add_foreign_key "users", "invite_codes"
  add_foreign_key "vpn_configs", "users"
  add_foreign_key "waitlist_entries", "invite_codes"
  add_foreign_key "xp_events", "users"
end
