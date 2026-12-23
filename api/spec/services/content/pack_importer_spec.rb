# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe Content::PackImporter, type: :service do
  let(:pack) { create(:content_pack, slug: "demo-pack", access_level: :essential) }
  let(:version) { create(:content_pack_version, content_pack: pack, version: "1.0.0", status: :verified) }

  around do |example|
    Dir.mktmpdir { |dir| @dir = dir; example.run }
  end

  def build_dir(files)
    ContentPackBuilder.build_dir(@dir, manifest: ContentPackBuilder::DEFAULT_MANIFEST, files: files)
  end

  let(:lesson_md) do
    <<~MD
      ---
      id: intro
      title: Introducao
      module: demo-mod
      ---
      # Ola

      conteudo
    MD
  end

  it "importa aulas, challenges e lab_templates sincronizando o tier do pack" do
    build_dir(
      "lessons/intro.md" => lesson_md,
      "challenges/c1.json" => { slug: "c1", name: "C1", category: "web", difficulty: "easy", xp_reward: 10 }.to_json,
      "labs/l1.json" => { docker_image: "org/lab:1", name: "Lab 1", ram_limit: 256 }.to_json
    )

    result = described_class.call(version: version, dir: @dir)
    expect(result).to be_ok

    lesson = Lesson.find_by(slug: "intro")
    expect(lesson.content_pack).to eq(pack)
    expect(lesson.access_level).to eq("essential")
    expect(lesson.current_version.git_sha).to eq("pack:demo-pack@1.0.0")

    challenge = Challenge.find_by(slug: "c1")
    expect(challenge.access_level).to eq("essential")
    expect(challenge.is_free).to be(false)
    expect(challenge.content_pack).to eq(pack)

    lab = LabTemplate.find_by(docker_image: "org/lab:1")
    expect(lab.access_level).to eq("essential")

    expect(version.reload).to be_imported
    expect(AuditEvent.where(action: "content_pack.imported")).to exist
  end

  it "e idempotente ao reimportar a mesma versao" do
    build_dir("lessons/intro.md" => lesson_md)
    described_class.call(version: version, dir: @dir)
    expect { described_class.call(version: version.reload, dir: @dir) }
      .not_to change(LessonVersion, :count)
  end

  it "supersede a versao anterior sem quebrar LessonProgress" do
    build_dir("lessons/intro.md" => lesson_md)
    described_class.call(version: version, dir: @dir)
    lesson = Lesson.find_by(slug: "intro")
    old_version = lesson.current_version
    user = create(:user)
    progress = LessonProgress.create!(user: user, lesson: lesson, lesson_version: old_version, status: :completed)

    v2 = create(:content_pack_version, content_pack: pack, version: "1.1.0", status: :verified)
    described_class.call(version: v2, dir: @dir)

    expect(old_version.reload).to be_superseded
    expect(progress.reload.lesson_version_id).to eq(old_version.id)
    expect(version.reload).to be_superseded
    expect(v2.reload).to be_imported
  end

  it "faz rollback total e marca failed quando um arquivo e invalido" do
    build_dir(
      "lessons/intro.md" => lesson_md,
      "challenges/bad.json" => { name: "sem slug" }.to_json
    )

    expect do
      result = described_class.call(version: version, dir: @dir)
      expect(result).not_to be_ok
    end.not_to change(Lesson, :count)

    expect(Challenge.count).to eq(0)
    expect(version.reload).to be_failed
    expect(version.error_message).to be_present
  end
end
