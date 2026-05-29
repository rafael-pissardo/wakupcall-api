# frozen_string_literal: true

class User < ApplicationRecord
  enum :status, { active: 0, suspended: 1, deleted: 2 }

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

  scope :not_deleted, -> { where.not(status: statuses[:deleted]) }

  def soft_delete!
    update!(status: :deleted, name: nil, avatar_url: nil)
    sessions.update_all(revoked_at: Time.current)
  end

  def blocked?(other_user)
    blocked_users.exists?(blocked_id: other_user.id) ||
      blocked_by_users.exists?(blocker_id: other_user.id)
  end
end
