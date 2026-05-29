# frozen_string_literal: true

class JwtService
  ALGORITHM = "HS256"
  ACCESS_TOKEN_TTL = 15.minutes

  class << self
    def encode(user, jti: SecureRandom.uuid)
      payload = {
        sub: user.id,
        jti: jti,
        exp: ACCESS_TOKEN_TTL.from_now.to_i,
        iat: Time.current.to_i
      }
      JWT.encode(payload, secret, ALGORITHM)
    end

    def decode(token)
      payload, = JWT.decode(token, secret, true, algorithm: ALGORITHM)
      payload.with_indifferent_access
    rescue JWT::DecodeError
      nil
    end

    private

    def secret
      ENV.fetch("JWT_SECRET", "development-jwt-secret-change-me")
    end
  end
end
