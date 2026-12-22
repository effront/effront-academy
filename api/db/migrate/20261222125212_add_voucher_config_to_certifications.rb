# frozen_string_literal: true

class AddVoucherConfigToCertifications < ActiveRecord::Migration[8.1]
  def change
    add_column :certifications, :voucher_max_attempts, :integer, default: 2, null: false
    add_column :certifications, :voucher_validity_days, :integer, default: 365, null: false
  end
end
