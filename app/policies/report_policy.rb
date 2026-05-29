# frozen_string_literal: true

class ReportPolicy < ApplicationPolicy
  def create?
    user.active?
  end
end
