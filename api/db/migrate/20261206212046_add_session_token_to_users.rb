# frozen_string_literal: true

class AddSessionTokenToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :session_token, :string
    add_index :users, :session_token, unique: true

    reversible do |dir|
      dir.up do
        User.in_batches.update_all("session_token = encode(gen_random_bytes(16), 'hex')") # rubocop:disable Rails/SkipsModelValidations
      end
    end
  end
end
