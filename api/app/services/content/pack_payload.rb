# frozen_string_literal: true

module Content
  # Formato canonico do payload de assinatura dos content packs.
  # Espelha o formato do Hackhub (manifest.json + sha256sum de 2 espacos,
  # ordenado lexicograficamente) com a tag propria "effront-pack-v1" e dois
  # campos de contexto a mais (slug e version) na segunda e terceira linhas.
  #
  # Layout exato (UTF-8, linhas unidas por "\n", com "\n" final):
  #
  #   effront-pack-v1
  #   <slug>
  #   <version>
  #   <sha256hex><2 espacos><caminho relativo com />
  #   ... (um por arquivo, ordenado lexicograficamente)
  #
  # Compartilhado entre Content::PackVerifier e a CLI bin/content_pack.
  module PackPayload
    TAG = "effront-pack-v1"
    SIGNATURE_FILENAME = "pack.sig"
    MANIFEST_FILENAME = "manifest.json"

    # Lixo de SO excluido do payload (igual ao Jy do Hackhub).
    OS_JUNK = [
      ".DS_Store",
      "thumbs.db",
      "desktop.ini"
    ].freeze

    module_function

    # Monta a string canonica a partir do slug, version e um mapa
    # { "caminho/relativo" => "sha256hex" }.
    def build(slug:, version:, file_digests:)
      lines = [TAG, slug.to_s, version.to_s]
      file_digests.keys.sort.each do |path|
        lines << "#{file_digests[path]}  #{path}"
      end
      "#{lines.join("\n")}\n"
    end

    # Decide se um caminho relativo entra no payload (e no hash).
    # Exclui a assinatura e lixo de SO; demais ocultos entram no hash
    # (e quebram a assinatura de proposito, igual ao Hackhub).
    def signable?(relative_path)
      base = File.basename(relative_path)
      return false if relative_path == SIGNATURE_FILENAME
      return false if OS_JUNK.include?(base.downcase)
      return false if base.start_with?("._")

      true
    end
  end
end
