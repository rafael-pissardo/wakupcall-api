# frozen_string_literal: true

class AlarmPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(owner_id: user.id)
    end
  end

  def show?
    record.owner_id == user.id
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

  def enable?
    show?
  end

  def disable?
    show?
  end
end
