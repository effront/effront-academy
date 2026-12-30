# frozen_string_literal: true

class User < ApplicationRecord
  include Hashable

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable, :lockable, :timeoutable,
         :argon2, argon2_options: { t_cost: 3, m_cost: 16, p_cost: 2 }

  enum :role, { student: 0, editor: 1, admin: 2, moderator: 3, support: 4 }

  belongs_to :invite_code, optional: true

  has_many :enrollments, dependent: :destroy
  has_many :learning_paths, through: :enrollments
  has_many :lesson_progress, dependent: :destroy
  has_many :notes, dependent: :destroy
  has_many :quiz_attempts, dependent: :destroy
  has_many :xp_events, dependent: :destroy
  has_many :certificates, dependent: :destroy
  has_many :entitlements, dependent: :destroy
  has_many :audit_events, dependent: :nullify
  has_many :lab_sessions, dependent: :destroy
  has_many :challenge_sessions, dependent: :destroy
  has_many :challenge_solves, class_name: "ChallengeSolve", dependent: :destroy
  has_many :task_submissions, dependent: :destroy
  has_many :exam_vouchers, dependent: :destroy
  has_many :exam_attempts, dependent: :destroy
  has_one :vpn_config, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :username, uniqueness: true, allow_nil: true,
                       format: { with: /\A[a-zA-Z0-9_-]+\z/,
                                 message: "only letters, numbers, hyphens and underscores" },
                       length: { minimum: 3, maximum: 30 }

  validates :hat_color, inclusion: { in: %w[white black grey red] }, allow_nil: true
  validates :profile_banner, inclusion: { in: %w[cyber-map] }, allow_nil: true

  validate :name_change_rate_limit, if: :name_changed?
  validate :username_change_rate_limit, if: :username_changed?

  before_save :stamp_name_changed_at, if: :name_changed?
  before_save :stamp_username_changed_at, if: :username_changed?
  before_create :generate_username, unless: -> { username.present? }
  before_create :generate_session_token, unless: -> { session_token.present? }
  # Troca de senha (reset por token ou PATCH /api/v1/users) invalida todas as
  # sessoes anteriores: o session_token muda e BaseController#validate_session_token!
  # derruba qualquer cookie que ainda carregue o token antigo.
  after_update :rotate_session_token!, if: :saved_change_to_encrypted_password?

  def rotate_session_token!
    update_column(:session_token, SecureRandom.hex(16)) # rubocop:disable Rails/SkipsModelValidations
  end

  private

  def name_change_rate_limit
    return if new_record?
    return if name_changed_at.nil?
    return unless name_changed_at.to_date == Date.current

    errors.add(:name, "só pode ser alterado uma vez por dia")
  end

  def username_change_rate_limit
    return if new_record?
    return if username_changed_at.nil?
    return unless username_changed_at.to_date == Date.current

    errors.add(:username, "só pode ser alterado uma vez por dia")
  end

  def stamp_name_changed_at
    return if new_record?

    self.name_changed_at = Time.current
  end

  def stamp_username_changed_at
    return if new_record?

    self.username_changed_at = Time.current
  end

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
