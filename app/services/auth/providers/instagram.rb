# frozen_string_literal: true

module Auth
  module Providers
    class Instagram
      def initialize(_token)
        @token = _token
      end

      def verify!
        unless ActiveModel::Type::Boolean.new.cast(ENV.fetch("INSTAGRAM_LOGIN_ENABLED", "false"))
          raise Error, "Instagram login is not enabled for WakupCall MVP"
        end

        raise Error, "Instagram login is not implemented yet"
      end
    end
  end
end
