# frozen_string_literal: true

require "zip"

module Content
  # Extrai um zip de content pack em diretorio de quarentena, aplicando limites
  # DURANTE a extracao: tamanho total, tamanho por entrada, numero de entradas,
  # path traversal, symlinks e zip bomb (razao de compressao). Nunca confia nos
  # tamanhos declarados no cabecalho do zip - conta os bytes de fato extraidos.
  #
  # Retorna um Result com o caminho extraido ou um erro tipado, sem tocar o banco.
  class PackArchive
    QUARANTINE_ROOT = Rails.root.join("tmp/content_packs/quarantine").freeze

    MAX_ENTRIES = 500
    MAX_ENTRY_BYTES = 5 * 1024 * 1024        # 5 MB por arquivo
    MAX_TOTAL_BYTES = 50 * 1024 * 1024       # 50 MB descompactado
    MAX_COMPRESSION_RATIO = 100              # razao descompactado/compactado
    READ_CHUNK = 64 * 1024

    Result = Struct.new(:ok, :path, :error_code, :error, keyword_init: true) do
      def ok? = ok
    end

    def self.call(zip_path:, label: nil)
      new(zip_path: zip_path, label: label).call
    end

    def initialize(zip_path:, label: nil)
      @zip_path = zip_path.to_s
      @label = label || SecureRandom.hex(8)
      @total_bytes = 0
      @entry_count = 0
    end

    def call
      return failure(:missing_archive, "Arquivo zip inexistente") unless File.file?(@zip_path)

      dest = prepare_destination
      extract_all(dest)
      Result.new(ok: true, path: dest.to_s)
    rescue PackArchiveError => e
      cleanup(dest)
      failure(e.code, e.message)
    rescue Zip::Error => e
      cleanup(dest)
      failure(:invalid_archive, "Zip invalido: #{e.message}")
    end

    private

    class PackArchiveError < StandardError
      attr_reader :code

      def initialize(code, message)
        @code = code
        super(message)
      end
    end

    def prepare_destination
      FileUtils.mkdir_p(QUARANTINE_ROOT)
      dest = QUARANTINE_ROOT.join(@label)
      FileUtils.rm_rf(dest)
      FileUtils.mkdir_p(dest)
      dest
    end

    def extract_all(dest)
      Zip::File.open(@zip_path) do |archive|
        archive.each do |entry|
          process_entry(entry, dest)
        end
      end
    end

    def process_entry(entry, dest)
      reject_symlink!(entry)
      relative = safe_relative_path!(entry.name)
      return if entry.directory?

      @entry_count += 1
      raise PackArchiveError.new(:too_many_entries, "Numero de arquivos excede o limite") if @entry_count > MAX_ENTRIES

      target = File.join(dest.to_s, relative)
      FileUtils.mkdir_p(File.dirname(target))
      write_entry(entry, target)
    end

    def reject_symlink!(entry)
      return unless entry.respond_to?(:symlink?) && entry.symlink?

      raise PackArchiveError.new(:symlink_rejected, "Symlink nao permitido: #{entry.name}")
    end

    def safe_relative_path!(name)
      cleaned = name.to_s.gsub("\\", "/")
      if cleaned.start_with?("/") || cleaned.match?(/\A[a-zA-Z]:/) || cleaned.split("/").include?("..")
        raise PackArchiveError.new(:path_traversal, "Caminho invalido no zip: #{name}")
      end

      cleaned
    end

    def write_entry(entry, target)
      written = 0
      input = entry.get_input_stream
      File.open(target, "wb") do |out|
        while (chunk = input.read(READ_CHUNK))
          written += chunk.bytesize
          guard_sizes!(written, entry)
          out.write(chunk)
        end
      end
      guard_zip_bomb!(written, entry)
    ensure
      input&.close
    end

    def guard_sizes!(written, entry)
      if written > MAX_ENTRY_BYTES
        raise PackArchiveError.new(:entry_too_large,
                                   "Arquivo excede o limite: #{entry.name}")
      end

      total = @total_bytes + written
      raise PackArchiveError.new(:archive_too_large, "Tamanho total excede o limite") if total > MAX_TOTAL_BYTES
    end

    def guard_zip_bomb!(written, entry)
      @total_bytes += written
      compressed = entry.compressed_size.to_i
      return if compressed.zero? || written < READ_CHUNK

      ratio = written.to_f / compressed
      return if ratio <= MAX_COMPRESSION_RATIO

      raise PackArchiveError.new(:zip_bomb, "Razao de compressao suspeita: #{entry.name}")
    end

    def failure(code, message)
      Result.new(ok: false, error_code: code, error: message)
    end

    def cleanup(dest)
      FileUtils.rm_rf(dest) if dest
    end
  end
end
