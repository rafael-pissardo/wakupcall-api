# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Authenticatable
  include Authorizable

  before_action :set_default_url_options

  private

  def set_default_url_options
    ActiveStorage::Current.url_options = {
      host: request.host,
      port: request.optional_port,
      protocol: request.protocol
    }
  end
end
