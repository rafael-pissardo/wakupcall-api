# frozen_string_literal: true

class UserDeviceSerializer < ApplicationSerializer
  attributes :id, :platform, :push_token, :app_version, :os_version, :device_model,
             :exact_alarm_capable, :last_seen_at, :created_at, :updated_at
end
