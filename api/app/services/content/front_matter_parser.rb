# frozen_string_literal: true

module Content
  class FrontMatterParser
    FRONT_MATTER_REGEX = /\A---\s*\n(.*?\n?)---\s*\n/m

    EXPECTED_KEYS = %w[
      id title module difficulty duration_minutes xp access lab_type prerequisites
    ].freeze

    Result = Struct.new(:front_matter, :content, keyword_init: true)

    def self.call(raw)
      new.call(raw)
    end

    def call(raw)
      return Result.new(front_matter: {}, content: raw.to_s) if raw.blank?

      match = raw.match(FRONT_MATTER_REGEX)
      if match
        yaml = YAML.safe_load(match[1], permitted_classes: [Date, Time]) || {}
        body = raw.sub(FRONT_MATTER_REGEX, "")
        validate_keys(yaml)
        Result.new(front_matter: yaml, content: body)
      else
        Result.new(front_matter: {}, content: raw)
      end
    end

    private

    def validate_keys(parsed)
      keys = parsed.transform_keys(&:to_s).keys
      missing = EXPECTED_KEYS - keys
      return if missing.empty?

      Rails.logger.info("FrontMatterParser: missing expected keys: #{missing.join(', ')}")
    end
  end
end
