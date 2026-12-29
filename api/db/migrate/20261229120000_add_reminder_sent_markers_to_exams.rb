# frozen_string_literal: true

class AddReminderSentMarkersToExams < ActiveRecord::Migration[8.1]
  def change
    add_column :exam_attempts, :lab_expiring_reminded_at, :datetime
    add_column :exam_attempts, :report_deadline_reminded_at, :datetime
    add_column :exam_vouchers, :expiring_reminded_at, :datetime
  end
end
