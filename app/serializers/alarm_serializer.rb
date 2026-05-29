# frozen_string_literal: true

class AlarmSerializer < ApplicationSerializer
  attributes :id, :title, :local_time, :timezone, :recurrence_rule, :enabled, :sound_mode,
             :created_at, :updated_at

  many :alarm_messages, resource: AlarmMessageSerializer, key: :messages
end
