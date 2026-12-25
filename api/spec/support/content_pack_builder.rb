# frozen_string_literal: true

require "zip"

# Helper de testes para montar diretorios de content pack, assinar com um par
# Ed25519 gerado na hora e empacotar em zip. Usado pelas specs de verifier,
# importer e archive.
module ContentPackBuilder
  module_function

  DEFAULT_MANIFEST = {
    "id" => "demo-pack",
    "name" => "Demo Pack",
    "version" => "1.0.0",
    "author" => "Effront",
    "description" => "Pack de teste",
    "apiVersion" => 1,
    "minPlatformVersion" => "1.0.0"
  }.freeze

  DEFAULT_LESSON = <<~MD
    ---
    id: intro
    title: Introducao
    module: demo-mod
    access: free
    duration_minutes: 20
    xp: 30
    ---
    # Introducao

    Conteudo da aula de teste.
  MD

  # Gera um par Ed25519 novo.
  def keypair
    OpenSSL::PKey.generate_key("ED25519")
  end

  # Monta um diretorio de pack com manifest + arquivos e retorna o path.
  # files: { "caminho/relativo" => "conteudo" }
  def build_dir(dir, manifest: DEFAULT_MANIFEST, files: { "lessons/intro.md" => DEFAULT_LESSON })
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, "manifest.json"), JSON.pretty_generate(manifest))
    files.each do |rel, content|
      abs = File.join(dir, rel)
      FileUtils.mkdir_p(File.dirname(abs))
      File.write(abs, content)
    end
    dir
  end

  # Assina o payload canonico e grava pack.sig no diretorio.
  def sign_dir(dir, key, slug:, version:)
    digests = signable_digests(dir)
    payload = Content::PackPayload.build(slug: slug, version: version, file_digests: digests)
    File.write(File.join(dir, "pack.sig"), Base64.strict_encode64(key.sign(nil, payload)))
  end

  def signable_digests(dir)
    base = Pathname.new(dir)
    Dir.glob(File.join(dir, "**", "*")).each_with_object({}) do |abs, acc|
      next if File.directory?(abs)

      rel = Pathname.new(abs).relative_path_from(base).to_s
      acc[rel] = Digest::SHA256.file(abs).hexdigest if Content::PackPayload.signable?(rel)
    end
  end

  # Empacota um diretorio em zip e devolve o caminho do zip.
  def zip_dir(dir, zip_path)
    base = Pathname.new(dir)
    Zip::File.open(zip_path, create: true) do |archive|
      Dir.glob(File.join(dir, "**", "*")).each do |abs|
        rel = Pathname.new(abs).relative_path_from(base).to_s
        next if File.directory?(abs)

        archive.get_output_stream(rel) { |f| f.write(File.read(abs)) }
      end
    end
    zip_path
  end

  # Cria um ContentPackKey persistido a partir de uma chave.
  def register_key(key, name: "Chave de teste")
    ContentPackKey.create!(name: name, public_key: key.public_to_pem, owner_email: "autor@example.com")
  end
end
