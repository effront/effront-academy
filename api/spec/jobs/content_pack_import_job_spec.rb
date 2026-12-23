# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe ContentPackImportJob, type: :job do
  let(:pack) { create(:content_pack, slug: "demo-pack", access_level: :free) }
  let(:version) { create(:content_pack_version, content_pack: pack, version: "1.0.0", status: :pending) }

  around do |example|
    Dir.mktmpdir { |dir| @dir = dir; example.run }
  end

  def build_zip
    src = File.join(@dir, "src")
    ContentPackBuilder.build_dir(src)
    ContentPackBuilder.zip_dir(src, File.join(@dir, "pack.zip"))
  end

  it "extrai, verifica e importa um pack valido (dev sem assinatura)" do
    described_class.perform_now(version.id, build_zip)

    expect(version.reload).to be_imported
    expect(Lesson.find_by(slug: "intro")).to be_present
    import = ContentPackImport.find_by(content_pack_version: version)
    expect(import).to be_completed
    expect(import.logs).to be_present
  end

  it "marca failed quando o zip faz path traversal" do
    bad = File.join(@dir, "bad.zip")
    Zip::File.open(bad, create: true) do |archive|
      archive.get_output_stream("../escape.md") { |f| f.write("x") }
    end

    described_class.perform_now(version.id, bad)
    expect(version.reload).to be_failed
    expect(ContentPackImport.find_by(content_pack_version: version)).to be_failed
  end
end
