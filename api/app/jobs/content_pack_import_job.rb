# frozen_string_literal: true

# Orquestra o import de uma versao de pack: extrai o zip em quarentena (com
# limites), verifica (estrutura + assinatura Ed25519 em producao) e, somente se
# valido, importa em transacao. Nunca importa um pack sem assinatura valida em
# producao. Todos os passos sao registrados em content_pack_imports.logs.
class ContentPackImportJob < ApplicationJob
  queue_as :content

  def perform(content_pack_version_id, zip_path)
    version = ContentPackVersion.find(content_pack_version_id)
    import = ContentPackImport.create!(
      content_pack_version: version, status: :running, started_at: Time.current
    )
    run(version, import, zip_path)
  end

  private

  def run(version, import, zip_path)
    archive = extract(import, zip_path)
    return fail_import(version, import, archive.error_code, archive.error) unless archive&.ok?

    verify = verify(import, version, archive.path)
    return fail_import(version, import, verify.error_code, verify.error) unless verify.ok?

    apply_verification(version, verify)
    Content::PackImporter.call(version: version, dir: archive.path, import: import)
  ensure
    cleanup(archive)
  end

  def extract(import, zip_path)
    import.log!("info", "extraindo arquivo em quarentena")
    Content::PackArchive.call(zip_path: zip_path, label: "import-#{import.id}")
  end

  def verify(import, version, dir)
    import.log!("info", "verificando pack")
    Content::PackVerifier.call(
      dir: dir,
      expected_slug: version.content_pack.slug,
      expected_version: version.version
    )
  end

  def apply_verification(version, verify)
    version.update!(
      status: :verified,
      verified_at: Time.current,
      manifest: verify.manifest,
      files_digest: verify.files_digest,
      content_pack_key: verify.content_pack_key,
      min_platform_version: verify.min_platform_version,
      api_version: verify.api_version,
      error_message: nil
    )
  end

  def fail_import(version, import, code, message)
    Rails.logger.warn("[CONTENT_PACK] import rejeitado (#{code}): #{message}")
    version.update!(status: :failed, error_message: "#{code}: #{message}")
    import.update!(status: :failed, finished_at: Time.current)
    import.log!("error", "import rejeitado", code: code, message: message)
  end

  def cleanup(archive)
    return unless archive.respond_to?(:path) && archive.path

    FileUtils.rm_rf(archive.path)
  end
end
