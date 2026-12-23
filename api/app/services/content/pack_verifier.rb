# frozen_string_literal: true

module Content
  # Verifica um content pack ja extraido em diretorio: estrutura, limites,
  # extensoes allowlist, higiene de arquivos, hashes, assinatura Ed25519 e
  # compatibilidade de versao. Nao toca o banco para escrita (so le as chaves).
  #
  # A assinatura so e exigida em producao (gate dev/prod, igual ao Hackhub);
  # em dev/test um pack sem assinatura valida e aceito.
  class PackVerifier
    ALLOWED_EXTENSIONS = %w[.md .json .svg].freeze
    SUPPORTED_API_VERSION = 1
    MAX_FILES = 500
    MAX_FILE_BYTES = 5 * 1024 * 1024
    MAX_TOTAL_BYTES = 50 * 1024 * 1024
    MAX_DEPTH = 6
    SIGNATURE_BYTES = 64

    Result = Struct.new(
      :ok, :error_code, :error, :manifest, :slug, :version,
      :files_digest, :file_digests, :content_pack_key,
      :min_platform_version, :api_version,
      keyword_init: true
    ) do
      def ok? = ok
    end

    def self.call(dir:, expected_slug: nil, expected_version: nil)
      new(dir: dir, expected_slug: expected_slug, expected_version: expected_version).call
    end

    def initialize(dir:, expected_slug: nil, expected_version: nil)
      @dir = dir.to_s
      @expected_slug = expected_slug
      @expected_version = expected_version
      @file_digests = {}
    end

    def call
      manifest = load_manifest
      scan_files
      files_digest = compute_files_digest
      slug = manifest.fetch("id")
      version = manifest.fetch("version")
      validate_identity!(manifest, slug, version)
      validate_compatibility!(manifest)
      key = verify_signature!(slug, version)
      success(manifest, slug, version, files_digest, key)
    rescue VerifyError => e
      Result.new(ok: false, error_code: e.code, error: e.message)
    end

    private

    class VerifyError < StandardError
      attr_reader :code

      def initialize(code, message)
        @code = code
        super(message)
      end
    end

    def fail!(code, message)
      raise VerifyError.new(code, message)
    end

    def load_manifest
      path = File.join(@dir, PackPayload::MANIFEST_FILENAME)
      fail!(:missing_manifest, "manifest.json ausente") unless File.file?(path)

      JSON.parse(File.read(path)).tap do |m|
        fail!(:invalid_manifest, "manifest.json invalido") unless m.is_a?(Hash)
        %w[id name version].each do |k|
          fail!(:invalid_manifest, "manifest sem campo #{k}") if m[k].blank?
        end
      end
    rescue JSON::ParserError => e
      fail!(:invalid_manifest, "manifest.json ilegivel: #{e.message}")
    end

    def scan_files
      entries = collect_files
      fail!(:no_files, "pack sem arquivos") if entries.empty?
      fail!(:too_many_files, "numero de arquivos excede o limite") if entries.size > MAX_FILES

      total = 0
      entries.each do |abs, rel|
        total += inspect_file(abs, rel)
        fail!(:archive_too_large, "tamanho total excede o limite") if total > MAX_TOTAL_BYTES
      end
    end

    def collect_files
      Dir.glob(File.join(@dir, "**", "*"), File::FNM_DOTMATCH).filter_map do |abs|
        next if File.directory?(abs)

        rel = Pathname.new(abs).relative_path_from(Pathname.new(@dir)).to_s
        [abs, rel]
      end
    end

    def inspect_file(abs, rel)
      fail!(:symlink_rejected, "symlink nao permitido: #{rel}") if File.symlink?(abs)
      reject_path_shape!(rel)
      reject_hygiene!(rel)
      size = File.size(abs)
      fail!(:file_too_large, "arquivo excede o limite: #{rel}") if size > MAX_FILE_BYTES
      digest_signable(abs, rel)
      size
    end

    def reject_path_shape!(rel)
      parts = rel.split("/")
      fail!(:path_traversal, "caminho invalido: #{rel}") if rel.start_with?("/") || parts.include?("..")
      fail!(:too_deep, "profundidade excede o limite: #{rel}") if parts.size > MAX_DEPTH
    end

    def reject_hygiene!(rel)
      base = File.basename(rel)
      return if rel == PackPayload::SIGNATURE_FILENAME

      fail!(:hidden_file, "arquivo oculto nao permitido: #{rel}") if base.start_with?(".")
      fail!(:os_junk, "lixo de SO nao permitido: #{rel}") if PackPayload::OS_JUNK.include?(base.downcase)
      return if base == PackPayload::MANIFEST_FILENAME

      ext = File.extname(base).downcase
      fail!(:bad_extension, "extensao fora da allowlist: #{rel}") unless ALLOWED_EXTENSIONS.include?(ext)
    end

    def digest_signable(abs, rel)
      return unless PackPayload.signable?(rel)

      @file_digests[rel] = Digest::SHA256.file(abs).hexdigest
    end

    def compute_files_digest
      Digest::SHA256.hexdigest(@file_digests.keys.sort.map { |p| "#{@file_digests[p]}  #{p}" }.join("\n"))
    end

    def validate_identity!(_manifest, slug, version)
      fail!(:slug_mismatch, "manifest.id (#{slug}) difere do slug esperado") if @expected_slug && slug != @expected_slug
      return unless @expected_version && version != @expected_version

      fail!(:version_mismatch, "manifest.version (#{version}) difere da versao esperada")
    end

    def validate_compatibility!(manifest)
      api = manifest["apiVersion"]
      fail!(:api_version, "apiVersion incompativel") if api.present? && api.to_i > SUPPORTED_API_VERSION

      min = manifest["minPlatformVersion"]
      return if min.blank?

      fail_min_platform!(min) if Gem::Version.new(min.to_s) > Gem::Version.new(Effront::PLATFORM_VERSION)
    rescue ArgumentError
      fail!(:invalid_min_platform, "minPlatformVersion invalido")
    end

    def fail_min_platform!(min)
      fail!(:min_platform_too_high, "minPlatformVersion #{min} maior que #{Effront::PLATFORM_VERSION}")
    end

    def verify_signature!(slug, version)
      payload = PackPayload.build(slug: slug, version: version, file_digests: @file_digests)
      signature = read_signature

      unless require_signature?
        return nil if signature.nil?

        return match_key_for(payload, signature)
      end

      fail!(:signature_missing, "pack.sig ausente") if signature.nil?
      match_key_for(payload, signature)
    end

    def read_signature
      path = File.join(@dir, PackPayload::SIGNATURE_FILENAME)
      return nil unless File.file?(path)

      raw = Base64.strict_decode64(File.read(path).strip)
      fail!(:signature_malformed, "assinatura com tamanho invalido") unless raw.bytesize == SIGNATURE_BYTES
      raw
    rescue ArgumentError
      fail!(:signature_malformed, "assinatura nao e base64 valido")
    end

    def match_key_for(payload, signature)
      ContentPackKey.find_each do |key|
        next if key.revoked?
        next unless valid_with?(key, payload, signature)

        return key
      end
      fail!(:signature_invalid, "nenhuma chave valida verifica a assinatura")
    end

    def valid_with?(key, payload, signature)
      pkey = OpenSSL::PKey.read(key.public_key)
      pkey.verify(nil, signature, payload)
    rescue OpenSSL::OpenSSLError
      false
    end

    def require_signature?
      Rails.env.production?
    end

    def success(manifest, slug, version, files_digest, key)
      Result.new(
        ok: true, manifest: manifest, slug: slug, version: version,
        files_digest: files_digest, file_digests: @file_digests, content_pack_key: key,
        min_platform_version: manifest["minPlatformVersion"], api_version: manifest["apiVersion"]
      )
    end
  end
end
