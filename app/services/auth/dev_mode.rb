# frozen_string_literal: true

module Auth
  module DevMode
    DEV_TOKEN_PREFIX = "dev-"

    module_function

    def enabled?
      return false if Rails.env.production?

      ActiveModel::Type::Boolean.new.cast(ENV.fetch("AUTH_DEV_MODE", "false"))
    end

    def dev_token?(token)
      token.to_s.start_with?(DEV_TOKEN_PREFIX)
    end
  end
end
