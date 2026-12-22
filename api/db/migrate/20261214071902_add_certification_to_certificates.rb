# frozen_string_literal: true

class AddCertificationToCertificates < ActiveRecord::Migration[8.1]
  def change
    add_reference :certificates, :certification, type: :uuid, foreign_key: true, null: true
    add_reference :certificates, :exam_attempt, type: :uuid, foreign_key: true, null: true
  end
end
