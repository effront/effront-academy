# frozen_string_literal: true

module Effront
  # Versao da plataforma, fonte unica da verdade no backend.
  # Lida de ENV (mesma variavel do health detailed), com fallback estavel.
  # Validada como semver para uso em comparacoes com min_platform_version dos packs.
  PLATFORM_VERSION = ENV.fetch("APP_VERSION", "1.9.0")

  begin
    Gem::Version.new(PLATFORM_VERSION)
  rescue ArgumentError
    raise "APP_VERSION invalido (esperado semver): #{PLATFORM_VERSION.inspect}"
  end
end
