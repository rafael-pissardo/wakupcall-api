# frozen_string_literal: true

module RackAttack
  module ClientIdentity
    module_function

    def from(request)
      request.env["warden"]&.user&.id ||
        request.get_header("HTTP_AUTHORIZATION").presence ||
        request.ip
    end
  end
end
