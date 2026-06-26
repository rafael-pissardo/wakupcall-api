# frozen_string_literal: true

class User < ApplicationRecord
  ALLOWED_AVATAR_CONTENT_TYPES = %w[image/jpeg image/jpg].freeze
  MAX_AVATAR_SIZE = 2.megabytes
  USERNAME_FORMAT = /\A[a-z0-9_]{3,20}\z/

  enum :status, { active: 0, suspended: 1, deleted: 2 }

  has_one_attached :avatar

  has_many :auth_identities, dependent: :destroy
  has_many :sessions, dependent: :destroy
  has_many :user_devices, dependent: :destroy
  has_many :alarms, foreign_key: :owner_id, inverse_of: :owner, dependent: :destroy
  has_many :wake_messages, foreign_key: :creator_id, inverse_of: :creator, dependent: :destroy
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :sender_id, inverse_of: :sender, dependent: :destroy
  has_many :received_invitations, class_name: "Invitation", foreign_key: :recipient_id, inverse_of: :recipient, dependent: :nullify
  has_many :alarm_shares, foreign_key: :sender_id, inverse_of: :sender, dependent: :destroy
  has_many :alarm_acknowledgements, dependent: :destroy
  has_many :app_events, dependent: :destroy
  has_many :blocked_users, foreign_key: :blocker_id, inverse_of: :blocker, dependent: :destroy
  has_many :blocked_by_users, class_name: "BlockedUser", foreign_key: :blocked_id, inverse_of: :blocked, dependent: :destroy
  has_many :reports, foreign_key: :reporter_id, inverse_of: :reporter, dependent: :destroy
  has_many :sent_wake_delivery_requests, class_name: "WakeDeliveryRequest", foreign_key: :sender_id, inverse_of: :sender, dependent: :destroy
  has_many :received_wake_delivery_requests, class_name: "WakeDeliveryRequest", foreign_key: :recipient_id, inverse_of: :recipient, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :locale, presence: true
  validates :timezone, presence: true
  validates :username,
            allow_nil: true,
            length: { in: 3..20 },
            uniqueness: { case_sensitive: false },
            format: { with: USERNAME_FORMAT }
  validate :timezone_must_be_valid
  validate :avatar_attachment_valid

  before_validation :normalize_username, if: -> { username.present? }

  scope :not_deleted, -> { where.not(status: statuses[:deleted]) }

  def soft_delete!
    avatar.purge if avatar.attached?
    update!(status: :deleted, name: nil, username: nil, avatar_url: nil)
    sessions.update_all(revoked_at: Time.current)
  end

  def sync_avatar_url!
    self.avatar_url = if avatar.attached?
      Rails.application.routes.url_helpers.rails_blob_url(avatar, only_path: false)
    end
    save!
  end

  def blocked?(other_user)
    blocked_users.exists?(blocked_id: other_user.id) ||
      blocked_by_users.exists?(blocker_id: other_user.id)
  end

  private

  def normalize_username
    self.username = username.strip.downcase
  end

  def timezone_must_be_valid
    return if timezone.blank?

    TZInfo::Timezone.get(timezone)
  rescue TZInfo::InvalidTimezoneIdentifier
    errors.add(:timezone, "must be a valid IANA timezone")
  end

  def avatar_attachment_valid
    return unless avatar.attached?

    unless ALLOWED_AVATAR_CONTENT_TYPES.include?(avatar.blob.content_type)
      errors.add(:avatar, "must be a JPEG image")
    end

    if avatar.blob.byte_size > MAX_AVATAR_SIZE
      errors.add(:avatar, "must be smaller than 2 MB")
    end
  end
end
