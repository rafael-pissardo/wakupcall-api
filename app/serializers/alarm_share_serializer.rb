# frozen_string_literal: true

class AlarmShareSerializer < ApplicationSerializer
  attributes :id, :status, :created_at, :updated_at

  attribute :alarm_id do |share|
    share.alarm_id
  end

  attribute :sender_id do |share|
    share.sender_id
  end
end
