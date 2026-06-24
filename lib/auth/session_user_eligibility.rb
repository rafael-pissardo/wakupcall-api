# frozen_string_literal: true

module Auth
  module SessionUserEligibility
    class IneligibleUser < StandardError; end

    module_function

    def ensure!(user)
      raise IneligibleUser unless eligible?(user)
    end

    def eligible?(user)
      return false unless user

      user.active?
    end
  end
end
