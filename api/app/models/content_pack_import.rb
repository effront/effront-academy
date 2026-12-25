# frozen_string_literal: true

class ContentPackImport < ApplicationRecord
  include Hashable

  enum :status, { pending: 0, running: 1, completed: 2, failed: 3 }

  belongs_to :content_pack_version

  def log!(level, message, context = {})
    entry = { "level" => level.to_s, "message" => message.to_s, "at" => Time.current.iso8601 }
    entry["context"] = context if context.present?
    self.logs = (logs || []) + [entry]
    save!
  end
end
