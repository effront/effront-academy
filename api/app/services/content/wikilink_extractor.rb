# frozen_string_literal: true

module Content
  # Extrai os alvos [[...]] de um markdown cru, devolvendo os textos unicos e ja
  # aparados. A regex evita quantificador aninhado (ReDoS): o miolo nao aceita
  # colchetes, entao nao ha ambiguidade de backtracking.
  class WikilinkExtractor
    PATTERN = /\[\[([^\[\]]+)\]\]/

    def self.call(body_raw)
      return [] if body_raw.blank?

      body_raw.scan(PATTERN).map { |match| match.first.strip }.compact_blank.uniq
    end
  end
end
