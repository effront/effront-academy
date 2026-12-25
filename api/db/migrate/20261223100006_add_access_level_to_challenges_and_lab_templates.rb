# frozen_string_literal: true

class AddAccessLevelToChallengesAndLabTemplates < ActiveRecord::Migration[8.1]
  def up
    add_column :challenges, :access_level, :integer, default: 0, null: false
    add_column :lab_templates, :access_level, :integer, default: 0, null: false

    # Backfill: challenges nao gratuitos herdam o tier essential (1), preservando
    # o gating binario anterior (is_free OR tier != free). lab_templates nao tem
    # is_free, entao ficam em free (0) ate serem importados por pack com tier.
    execute "UPDATE challenges SET access_level = 1 WHERE is_free = false"
  end

  def down
    remove_column :challenges, :access_level
    remove_column :lab_templates, :access_level
  end
end
