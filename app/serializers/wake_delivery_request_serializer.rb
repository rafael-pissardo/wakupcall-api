# frozen_string_literal: true

class WakeDeliveryRequestSerializer < ApplicationSerializer
  attributes :id, :scheduled_at, :timezone, :status, :reveal_audio_at, :created_at, :updated_at

  attribute :sender_id do |request|
    request.sender_id
  end

  attribute :recipient_id do |request|
    request.recipient_id
  end

  attribute :recipient_name do |request|
    request.recipient.name
  end

  attribute :sender_name do |request|
    request.sender.name
  end

  attribute :sender_avatar_url do |request|
    request.sender.avatar_url
  end

  attribute :recipient_avatar_url do |request|
    request.recipient.avatar_url
  end

  attribute :preview_allowed do |request|
    audio_revealed?(request)
  end

  attribute :audio_url do |request|
    next nil unless audio_revealed?(request)
    next nil unless params[:viewer]&.id == request.recipient_id

    message = request.wake_message
    next nil unless message.audio.attached?

    Rails.application.routes.url_helpers.rails_blob_url(message.audio, only_path: false)
  rescue StandardError
    nil
  end

  attribute :wake_message_id do |request|
    request.wake_message_id
  end

  attribute :recipient_alarm_id do |request|
    request.recipient_alarm_id
  end

  private

  def audio_revealed?(request)
    request.audio_revealed?
  end
end
