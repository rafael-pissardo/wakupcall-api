# frozen_string_literal: true

class BlockedUserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(blocker_id: user.id)
    end
  end

  def create?
    user.active? && record.blocker_id == user.id
  end

  def destroy?
    record.blocker_id == user.id
  end
end
