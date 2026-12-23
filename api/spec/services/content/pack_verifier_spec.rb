# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe Content::PackVerifier, type: :service do
  let(:key) { ContentPackBuilder.keypair }

  around do |example|
    Dir.mktmpdir { |dir| @dir = dir; example.run }
  end

  def build(manifest: ContentPackBuilder::DEFAULT_MANIFEST, files: nil, sign: true, register: true)
    opts = files ? { manifest: manifest, files: files } : { manifest: manifest }
    ContentPackBuilder.build_dir(@dir, **opts)
    ContentPackBuilder.register_key(key) if register
    ContentPackBuilder.sign_dir(@dir, key, slug: manifest["id"], version: manifest["version"]) if sign
  end

  def verify(expected_slug: "demo-pack", expected_version: "1.0.0")
    described_class.call(dir: @dir, expected_slug: expected_slug, expected_version: expected_version)
  end

  it "aceita um pack valido e assinado por chave registrada" do
    build
    result = verify
    expect(result).to be_ok
    expect(result.slug).to eq("demo-pack")
    expect(result.content_pack_key).to be_present
    expect(result.files_digest).to be_present
  end

  it "rejeita quando 1 byte do conteudo e alterado apos a assinatura" do
    build
    File.write(File.join(@dir, "lessons/intro.md"), "conteudo adulterado")
    expect(verify.error_code).to eq(:signature_invalid)
  end

  it "rejeita assinatura malformada" do
    build(sign: false)
    File.write(File.join(@dir, "pack.sig"), "nao-e-base64-de-64-bytes!!")
    expect(verify.error_code).to eq(:signature_malformed)
  end

  it "rejeita quando a assinatura e de chave desconhecida" do
    build(register: false)
    expect(verify.error_code).to eq(:signature_invalid)
  end

  it "rejeita quando a chave que assinou foi revogada" do
    build
    ContentPackKey.find_by(fingerprint: Digest::SHA256.hexdigest(key.public_to_der)).revoke!
    expect(verify.error_code).to eq(:signature_invalid)
  end

  it "rejeita lixo de SO (.DS_Store)" do
    build(files: { "lessons/intro.md" => "x", ".DS_Store" => "junk" }, sign: false)
    expect(verify.error_code).to eq(:hidden_file)
  end

  it "rejeita arquivo oculto" do
    build(files: { "lessons/intro.md" => "x", ".env" => "SECRET=1" }, sign: false)
    expect(verify.error_code).to eq(:hidden_file)
  end

  it "rejeita extensao fora da allowlist" do
    build(files: { "lessons/intro.md" => "x", "notes.txt" => "nope" }, sign: false)
    expect(verify.error_code).to eq(:bad_extension)
  end

  it "rejeita symlink" do
    build(sign: false)
    File.symlink("/etc/passwd", File.join(@dir, "lessons/link.md"))
    expect(verify.error_code).to eq(:symlink_rejected)
  end

  it "rejeita arquivo acima do limite de tamanho" do
    stub_const("#{described_class}::MAX_FILE_BYTES", 5)
    build(files: { "lessons/intro.md" => "0123456789" }, sign: false)
    expect(verify.error_code).to eq(:file_too_large)
  end

  it "rejeita manifest.id divergente do slug esperado" do
    build
    expect(verify(expected_slug: "outro-slug").error_code).to eq(:slug_mismatch)
  end

  it "rejeita min_platform_version maior que a da plataforma" do
    manifest = ContentPackBuilder::DEFAULT_MANIFEST.merge("minPlatformVersion" => "99.0.0")
    build(manifest: manifest)
    expect(verify.error_code).to eq(:min_platform_too_high)
  end

  it "rejeita apiVersion incompativel" do
    manifest = ContentPackBuilder::DEFAULT_MANIFEST.merge("apiVersion" => 99)
    build(manifest: manifest)
    expect(verify.error_code).to eq(:api_version)
  end

  it "rejeita manifest ausente" do
    expect(verify.error_code).to eq(:missing_manifest)
  end

  context "quando em producao (assinatura obrigatoria)" do
    before { allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new("production")) }

    it "rejeita pack sem assinatura" do
      build(sign: false)
      expect(verify.error_code).to eq(:signature_missing)
    end

    it "aceita pack valido e assinado" do
      build
      expect(verify).to be_ok
    end
  end

  it "nao cria registros no banco" do
    build
    expect { verify }.not_to change(ContentPackVersion, :count)
  end
end
