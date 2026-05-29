# frozen_string_literal: true

class BlockedUser < ApplicationRecord
  belongs_to :blocker, class_name: "User", inverse_of: :blocked_users
  belongs_to :blocked, class_name: "User", inverse_of: :blocked_by_users

  validates :blocked_id, uniqueness: { scope: :blocker_id }
  validate :cannot_block_self

  private

  def cannot_block_self
    return unless blocker_id == blocked_id

    errors.add(:blocked_id, "cannot block yourself")
  end
end
