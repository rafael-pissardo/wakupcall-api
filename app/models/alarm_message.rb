# frozen_string_literal: true

class AlarmMessage < ApplicationRecord
  belongs_to :alarm
  belongs_to :wake_message

  validates :position, numericality: { greater_than_or_equal_to: 0 }
  validates :wake_message_id, uniqueness: { scope: :alarm_id }

  scope :sealed, -> { where(sealed: true) }

  def audio_revealed?(at: Time.current)
    !sealed || reveal_audio_at.blank? || at >= reveal_audio_at
  end
end
