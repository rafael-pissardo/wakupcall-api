# frozen_string_literal: true

class WakeMessagePolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(creator_id: user.id)
    end
  end

  def show?
    record.creator_id == user.id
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

  def upload_audio?
    show?
  end
end
