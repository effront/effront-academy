# frozen_string_literal: true

module Content
  class MarkdownSanitizer
    ALLOWED_ELEMENTS = %w[
      h1 h2 h3 h4 h5 h6 p a img ul ol li blockquote pre code
      em strong del table thead tbody tr th td br hr div span
      sup sub mark details summary
    ].freeze

    ALLOWED_ATTRIBUTES = {
      "a" => %w[href title target rel],
      "img" => %w[src alt title width height],
      "code" => %w[class],
      "pre" => %w[class],
      "th" => %w[align],
      "td" => %w[align],
      "div" => %w[class],
      "span" => %w[class]
    }.freeze

    ALLOWED_PROTOCOLS = {
      "a" => { "href" => ["http", "https", "mailto", :relative] },
      "img" => { "src" => %w[http https data] }
    }.freeze

    CONFIG = Sanitize::Config.freeze_config(
      elements: ALLOWED_ELEMENTS,
      attributes: ALLOWED_ATTRIBUTES,
      protocols: ALLOWED_PROTOCOLS,
      remove_contents: %w[script style],
      css: { properties: [] }
    )

    def call(html)
      return "" if html.blank?

      Sanitize.fragment(html, CONFIG)
    end

    def self.call(html)
      new.call(html)
    end
  end
end
