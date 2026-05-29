# frozen_string_literal: true

module TokenDigester
  module_function

  def digest(token, pepper: refresh_pepper)
    Digest::SHA256.hexdigest("#{pepper}#{token}")
  end

  def refresh_pepper
    ENV.fetch("REFRESH_TOKEN_PEPPER", "development-pepper")
  end
end
