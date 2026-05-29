# frozen_string_literal: true

class SessionPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(user_id: user.id).active
    end
  end

  def show?
    record.user_id == user.id
  end

  def destroy?
    record.user_id == user.id
  end
end
