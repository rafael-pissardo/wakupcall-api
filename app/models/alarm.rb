# frozen_string_literal: true

class Alarm < ApplicationRecord
  SOUND_MODES = %w[default vibrate silent].freeze

  belongs_to :owner, class_name: "User", inverse_of: :alarms
  has_many :alarm_messages, dependent: :destroy
  has_many :wake_messages, through: :alarm_messages
  has_many :alarm_shares, dependent: :destroy
  has_many :alarm_occurrences, dependent: :destroy
  has_many :recipient_wake_delivery_requests, class_name: "WakeDeliveryRequest", foreign_key: :recipient_alarm_id, inverse_of: :recipient_alarm, dependent: :nullify

  validates :title, presence: true
  validates :local_time, presence: true
  validates :timezone, presence: true
  validates :sound_mode, inclusion: { in: SOUND_MODES }
  validate :recurrence_rule_shape

  scope :enabled, -> { where(enabled: true) }

  private

  def recurrence_rule_shape
    return if recurrence_rule.blank?

    type = recurrence_rule["type"] || recurrence_rule[:type]
    return if %w[once daily weekly].include?(type)

    errors.add(:recurrence_rule, "must include a valid type (once, daily, weekly)")
  end
end
