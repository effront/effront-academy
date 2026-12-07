# frozen_string_literal: true

class RevalidateUnentitledProgress < ActiveRecord::Migration[8.1]
  def up
    reverted = Learning::ProgressRevalidator.call
    say "Reverted #{reverted} illegitimate progress/certificate records"
  end

  def down
    say "Cannot undo progress revalidation - data was illegitimate"
  end
end
