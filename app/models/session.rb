# frozen_string_literal: true

class Session < ApplicationRecord
  REFRESH_TOKEN_TTL = 30.days

  belongs_to :user
  belongs_to :user_device, optional: true

  validates :refresh_token_digest, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :active, -> { where(revoked_at: nil).where("expires_at > ?", Time.current) }

  def revoke!
    update!(revoked_at: Time.current)
  end

  def active?
    revoked_at.nil? && expires_at > Time.current
  end
end
