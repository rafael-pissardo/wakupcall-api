# frozen_string_literal: true

module Authenticatable
  extend ActiveSupport::Concern

  included do
    attr_reader :current_user, :current_session
  end

  private

  def authenticate_user!
    token = bearer_token
    return render_unauthorized unless token

    payload = JwtService.decode(token)
    return render_unauthorized unless payload

    @current_user = User.not_deleted.find_by(id: payload[:sub])
    render_unauthorized unless @current_user&.active?
  end

  def optional_authenticate_user!
    token = bearer_token
    return unless token

    payload = JwtService.decode(token)
    return unless payload

    @current_user = User.not_deleted.find_by(id: payload[:sub])
  end

  def bearer_token
    header = request.headers["Authorization"]
    return nil unless header&.start_with?("Bearer ")

    header.split(" ", 2).last
  end

  def render_unauthorized
    Api::ErrorRenderer.render(self, status: :unauthorized, code: "unauthorized", message: "Authentication required")
  end

  def request_meta
    {
      user_agent: request.user_agent,
      ip_address: request.remote_ip
    }
  end
end
