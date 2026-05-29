# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def show?
    record.id == user.id
  end

  def update?
    show?
  end

  def destroy?
    show?
  end
end
