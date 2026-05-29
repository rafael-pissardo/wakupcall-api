# frozen_string_literal: true

Rails.application.config.filter_parameters += [
  :password, :token, :access_token, :refresh_token, :id_token, :authorization,
  :secret, :jwt, :refresh_token_digest, :token_digest, :raw_profile
]
