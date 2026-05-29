# frozen_string_literal: true

class AppEventPolicy < ApplicationPolicy
  def create?
    user.active?
  end
end
