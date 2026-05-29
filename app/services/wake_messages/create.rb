# frozen_string_literal: true

module WakeMessages
  class Create
    def initialize(user:, params:, audio: nil)
      @user = user
      @params = params
      @audio = audio
    end

    def call
      message = @user.wake_messages.build(@params)
      message.audio.attach(@audio) if @audio.present?
      message.save!
      AudioMetadataJob.perform_later(message.id) if message.audio.attached?
      message
    end
  end
end
