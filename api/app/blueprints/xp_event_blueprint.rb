# frozen_string_literal: true

class XpEventBlueprint < Blueprinter::Base
  identifier :id

  fields :event_type, :points, :source_type, :source_id, :created_at
end
