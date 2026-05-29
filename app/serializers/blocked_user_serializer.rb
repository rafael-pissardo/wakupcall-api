# frozen_string_literal: true

class BlockedUserSerializer < ApplicationSerializer
  attributes :id, :created_at

  attribute :blocker_id do |record|
    record.blocker_id
  end

  attribute :blocked_id do |record|
    record.blocked_id
  end
end
