# frozen_string_literal: true

class WakeDeliveryRequest < ApplicationRecord
  enum :status, {
    pending: "pending",
    accepted: "accepted",
    declined: "declined",
    expired: "expired",
    delivered: "delivered",
    cancelled: "cancelled"
  }

  belongs_to :sender, class_name: "User", inverse_of: :sent_wake_delivery_requests
  belongs_to :recipient, class_name: "User", inverse_of: :received_wake_delivery_requests
  belongs_to :wake_message
  belongs_to :recipient_alarm, class_name: "Alarm", optional: true

  validates :scheduled_at, presence: true
  validates :timezone, presence: true
  validate :recipient_not_blocked
  validate :scheduled_in_future, on: :create

  scope :for_recipient, ->(user) { where(recipient: user) }
  scope :for_sender, ->(user) { where(sender: user) }

  def audio_revealed?(at: Time.current)
    reveal_audio_at.blank? || at >= reveal_audio_at
  end

  private

  def recipient_not_blocked
    return unless sender && recipient

    if sender.blocked?(recipient)
      errors.add(:recipient, "is blocked")
    end
  end

  def scheduled_in_future
    return unless scheduled_at.present?

    if scheduled_at <= Time.current
      errors.add(:scheduled_at, "must be in the future")
    end
  end
end
