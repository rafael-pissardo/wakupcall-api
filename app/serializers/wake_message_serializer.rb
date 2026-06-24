# frozen_string_literal: true

class WakeMessageSerializer < ApplicationSerializer
  attributes :id, :title, :duration_seconds, :checksum, :created_at, :updated_at

  attribute :preview_allowed do |message|
    !sealed_for_viewer?(message)
  end

  attribute :audio_url do |message|
    next nil if sealed_for_viewer?(message)

    audio_url_for(message)
  end

  attribute :creator_id do |message|
    message.creator_id
  end

  private

  def sealed_for_viewer?(message)
    viewer = params[:viewer]
    return false unless viewer

    message.alarm_messages.any? do |am|
      am.sealed && am.reveal_audio_at.present? && Time.current < am.reveal_audio_at &&
        am.alarm.owner_id == viewer.id
    end
  end

  def audio_url_for(message)
    Storage::BlobUrl.for(message.audio)
  end
end
