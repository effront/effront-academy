# frozen_string_literal: true

module Content
  class MarkdownParser
    RENDERER_OPTIONS = {
      hard_wrap: true,
      link_attributes: { rel: "noopener noreferrer", target: "_blank" }
    }.freeze

    EXTENSIONS = {
      autolink: true,
      fenced_code_blocks: true,
      tables: true,
      strikethrough: true,
      no_intra_emphasis: true,
      highlight: true
    }.freeze

    def initialize
      renderer = Redcarpet::Render::HTML.new(RENDERER_OPTIONS)
      @markdown = Redcarpet::Markdown.new(renderer, EXTENSIONS)
    end

    def call(raw_markdown)
      return "" if raw_markdown.blank?

      @markdown.render(raw_markdown)
    end

    def self.call(raw_markdown)
      new.call(raw_markdown)
    end
  end
end
