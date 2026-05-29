# frozen_string_literal: true

class UserDevicePolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(user_id: user.id)
    end
  end

  def show?
    record.user_id == user.id
  end

  def create?
    user.active?
  end

  def update?
    show?
  end

  def destroy?
    show?
  end
end
