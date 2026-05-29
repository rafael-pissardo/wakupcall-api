# frozen_string_literal: true

class AlarmAcknowledgementSerializer < ApplicationSerializer
  attributes :id, :action, :acknowledged_at, :created_at

  attribute :alarm_occurrence_id do |ack|
    ack.alarm_occurrence_id
  end

  attribute :user_id do |ack|
    ack.user_id
  end
end
