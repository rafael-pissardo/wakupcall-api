# frozen_string_literal: true

class Invitation < ApplicationRecord
  enum :status, { pending: 0, accepted: 1, declined: 2, expired: 3 }

  belongs_to :sender, class_name: "User", inverse_of: :sent_invitations
  belongs_to :recipient, class_name: "User", optional: true, inverse_of: :received_invitations

  validates :recipient_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :token_digest, presence: true, uniqueness: true

  scope :active_pending, -> { pending.where("expires_at IS NULL OR expires_at > ?", Time.current) }

  def expired?
    expires_at.present? && expires_at <= Time.current
  end
end
