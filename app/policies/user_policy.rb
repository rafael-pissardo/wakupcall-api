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

  def upload_avatar?
    show?
  end

  def remove_avatar?
    show?
  end

  def lookup?
    user.present?
  end

  def search?
    user.present?
  end
end
