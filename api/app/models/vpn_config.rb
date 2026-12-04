# frozen_string_literal: true

class VpnConfig < ApplicationRecord
  include Hashable

  encrypts :private_key_encrypted, deterministic: false

  belongs_to :user

  validates :user_id, uniqueness: true
  validates :assigned_ip, presence: true, uniqueness: true
  validates :public_key, presence: true
  validates :private_key_encrypted, presence: true
  validates :config_data, presence: true
end
