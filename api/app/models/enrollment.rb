# frozen_string_literal: true

class Enrollment < ApplicationRecord
  include Hashable

  enum :status, { active: 0, completed: 1, dropped: 2 }

  belongs_to :user
  belongs_to :learning_path

  validates :user_id, uniqueness: { scope: :learning_path_id }
end
