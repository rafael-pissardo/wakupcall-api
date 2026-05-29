# frozen_string_literal: true

class AlarmOccurrenceSerializer < ApplicationSerializer
  attributes :id, :triggered_at, :timezone, :created_at

  attribute :alarm_id do |occurrence|
    occurrence.alarm_id
  end
end
