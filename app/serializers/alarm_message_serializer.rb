# frozen_string_literal: true

class AlarmMessageSerializer < ApplicationSerializer
  attributes :id, :position, :sealed, :reveal_audio_at, :created_at

  one :wake_message, resource: WakeMessageSerializer
end
