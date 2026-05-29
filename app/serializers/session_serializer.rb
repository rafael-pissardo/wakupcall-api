# frozen_string_literal: true

class SessionSerializer < ApplicationSerializer
  attributes :id, :expires_at, :revoked_at, :user_agent, :ip_address, :created_at

  attribute :device do |session|
    next nil unless session.user_device

    {
      id: session.user_device.id,
      platform: session.user_device.platform,
      device_model: session.user_device.device_model
    }
  end
end
