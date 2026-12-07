# frozen_string_literal: true

class User < ApplicationRecord
  include Hashable

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable, :lockable, :timeoutable,
         :argon2, argon2_options: { t_cost: 3, m_cost: 16, p_cost: 2 }

  enum :role, { student: 0, editor: 1, admin: 2 }

  belongs_to :invite_code, optional: true

  has_many :enrollments, dependent: :destroy
  has_many :learning_paths, through: :enrollments
  has_many :lesson_progress, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy
  has_many :xp_events, dependent: :destroy
  has_many :certificates, dependent: :destroy
  has_many :entitlements, dependent: :destroy
  has_many :audit_events, dependent: :nullify
  has_many :lab_sessions, dependent: :destroy
  has_many :task_submissions, dependent: :destroy
  has_one :vpn_config, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :username, uniqueness: true, allow_nil: true,
                       format: { with: /\A[a-zA-Z0-9_-]+\z/,
                                 message: "only letters, numbers, hyphens and underscores" },
                       length: { minimum: 3, maximum: 30 }

  before_create :generate_username, unless: -> { username.present? }
  before_create :generate_session_token, unless: -> { session_token.present? }

  def rotate_session_token!
    update_column(:session_token, SecureRandom.hex(16)) # rubocop:disable Rails/SkipsModelValidations
  end

  private

  def generate_session_token
    self.session_token = SecureRandom.hex(16)
  end

  def generate_username
    base = (name.presence || email.split("@").first)
           .unicode_normalize(:nfkd)
           .gsub(/[^\x00-\x7F]/, "")
           .downcase
           .gsub(/[^a-z0-9]+/, "-")
           .gsub(/\A-|-\z/, "")
           .truncate(25, omission: "")

    base = "user" if base.length < 3

    candidate = base
    suffix = 0
    while User.exists?(username: candidate)
      suffix += 1
      candidate = "#{base}-#{suffix}"
    end
    self.username = candidate
  end

  public

  def send_devise_notification(notification, *)
    devise_mailer.send(notification, self, *).deliver_later
  end

  def total_xp
    xp_events.sum(:points)
  end

  def active_entitlement
    entitlements.active.order(tier: :desc).first
  end

  def tier
    active_entitlement&.tier || "free"
  end

  STREAK_MILESTONES = { 7 => 50, 30 => 200, 100 => 500, 365 => 1000 }.freeze

  def bump_streak!
    today = Date.current
    return if last_activity_date == today

    self.current_streak = if streak_continues?(today)
                            current_streak + 1
                          else
                            1
                          end

    self.longest_streak = current_streak if current_streak > longest_streak
    self.last_activity_date = today
    save!

    if (bonus = STREAK_MILESTONES[current_streak])
      XpGrantJob.perform_later(id, :streak_bonus, bonus, source_type: "User", source_id: id)
    end
  end

  def streak_continues?(today)
    last_activity_date == today - 1 ||
      (last_activity_date == today - 2 && streak_freeze_used_on == today - 1)
  end

  def check_streak_freeze!
    today = Date.current
    return false if last_activity_date == today
    return false if last_activity_date.nil?
    return false if streak_freeze_used_on == today
    return false unless last_activity_date == today - 1 && streak_freezes_available.positive?

    self.streak_freezes_available -= 1
    self.streak_freeze_used_on = today
    save!
  end

  def streak_status
    today = Date.current
    if current_streak.positive? && last_activity_date == today
      "active"
    elsif current_streak.positive? && streak_freeze_used_on == today
      "frozen"
    elsif current_streak.positive? && last_activity_date == today - 1
      "pending"
    else
      "inactive"
    end
  end
end
