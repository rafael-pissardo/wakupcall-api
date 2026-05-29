# frozen_string_literal: true

class AudioMetadataJob < ApplicationJob
  queue_as :default

  def perform(wake_message_id)
    message = WakeMessage.find_by(id: wake_message_id)
    return unless message&.audio&.attached?
    return if message.duration_seconds.present?

    message.update!(duration_seconds: message.duration_seconds || 30)
  end
end
