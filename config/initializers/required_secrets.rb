# frozen_string_literal: true

if Rails.env.production?
  INSECURE_JWT_SECRETS = [
    "development-jwt-secret-change-me",
    "change-me-in-production"
  ].freeze

  INSECURE_PEPPERS = [
    "development-pepper",
    "change-me-in-production"
  ].freeze

  jwt_secret = ENV["JWT_SECRET"]
  if jwt_secret.blank? || INSECURE_JWT_SECRETS.include?(jwt_secret) || jwt_secret.length < 32
    raise "JWT_SECRET must be set in production with at least 32 characters"
  end

  pepper = ENV["REFRESH_TOKEN_PEPPER"]
  if pepper.blank? || INSECURE_PEPPERS.include?(pepper) || pepper.length < 16
    raise "REFRESH_TOKEN_PEPPER must be set in production with at least 16 characters"
  end
end
