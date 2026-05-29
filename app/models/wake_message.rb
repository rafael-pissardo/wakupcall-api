# frozen_string_literal: true

class WakeMessage < ApplicationRecord
  ALLOWED_CONTENT_TYPES = %w[
    audio/m4a audio/mp4 audio/mpeg audio/wav audio/aac audio/x-m4a
  ].freeze
  MAX_DURATION_SECONDS = 60
  MAX_FILE_SIZE = 5.megabytes

  belongs_to :creator, class_name: "User", inverse_of: :wake_messages
  has_many :alarm_messages, dependent: :destroy
  has_many :alarms, through: :alarm_messages
  has_many :wake_delivery_requests, dependent: :restrict_with_error
  has_one_attached :audio

  validates :title, presence: true
  validates :duration_seconds, numericality: { greater_than: 0, less_than_or_equal_to: MAX_DURATION_SECONDS }, allow_nil: true
  validate :audio_attachment_valid

  def audio_revealed?(at: Time.current)
    alarm_messages.where(sealed: true).none? { |am| am.reveal_audio_at.present? && at < am.reveal_audio_at }
  end

  def sealed_for?(viewer)
    alarm_messages.sealed.any? do |am|
      am.alarm.owner_id == viewer.id && am.reveal_audio_at.present? && Time.current < am.reveal_audio_at
    end
  end

  private

  def audio_attachment_valid
    return unless audio.attached?

    unless ALLOWED_CONTENT_TYPES.include?(audio.blob.content_type)
      errors.add(:audio, "must be a supported audio format")
    end

    if audio.blob.byte_size > MAX_FILE_SIZE
      errors.add(:audio, "must be smaller than 5 MB")
    end
  end
end
