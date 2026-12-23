# frozen_string_literal: true

require "rails_helper"
require "tmpdir"
require "zip"

RSpec.describe Content::PackArchive, type: :service do
  around do |example|
    Dir.mktmpdir { |dir| @tmp = dir; example.run }
  end

  def zip_with(entries)
    path = File.join(@tmp, "pack.zip")
    Zip::File.open(path, create: true) do |archive|
      entries.each do |name, content|
        archive.get_output_stream(name) { |f| f.write(content) }
      end
    end
    path
  end

  it "extrai um zip valido para a quarentena" do
    result = described_class.call(zip_path: zip_with("manifest.json" => "{}", "lessons/a.md" => "x"))
    expect(result).to be_ok
    expect(File.read(File.join(result.path, "lessons/a.md"))).to eq("x")
    FileUtils.rm_rf(result.path)
  end

  it "rejeita path traversal" do
    path = File.join(@tmp, "evil.zip")
    Zip::File.open(path, create: true) do |archive|
      archive.get_output_stream("../escape.md") { |f| f.write("x") }
    end
    result = described_class.call(zip_path: path)
    expect(result).not_to be_ok
    expect(result.error_code).to eq(:path_traversal)
  end

  it "rejeita quando ha arquivos demais" do
    stub_const("#{described_class}::MAX_ENTRIES", 2)
    entries = { "a.md" => "1", "b.md" => "2", "c.md" => "3" }
    result = described_class.call(zip_path: zip_with(entries))
    expect(result.error_code).to eq(:too_many_entries)
  end

  it "rejeita entrada maior que o limite" do
    stub_const("#{described_class}::MAX_ENTRY_BYTES", 4)
    result = described_class.call(zip_path: zip_with("big.md" => "abcdefghij"))
    expect(result.error_code).to eq(:entry_too_large)
  end

  it "rejeita zip bomb pela razao de compressao" do
    stub_const("#{described_class}::MAX_COMPRESSION_RATIO", 2)
    stub_const("#{described_class}::READ_CHUNK", 8)
    result = described_class.call(zip_path: zip_with("bomb.md" => "0" * 100_000))
    expect(result.error_code).to eq(:zip_bomb)
  end

  it "retorna erro para zip inexistente" do
    result = described_class.call(zip_path: File.join(@tmp, "nope.zip"))
    expect(result.error_code).to eq(:missing_archive)
  end
end
