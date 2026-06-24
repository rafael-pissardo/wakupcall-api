# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      def google
        authenticate_social("google", params.require(:id_token))
      end

      def facebook
        authenticate_social("facebook", params.require(:access_token))
      end

      def instagram
        result = Auth::ExchangeSocialToken.new(
          provider: "instagram",
          token: params[:access_token] || params[:id_token],
          device_params: device_params,
          request_meta: request_meta
        ).call

        render json: token_payload(result.tokens).merge(
          user: UserSerializer.new(result.user).serializable_hash
        ), status: :created
      rescue Auth::Providers::Error => e
        status = ActiveModel::Type::Boolean.new.cast(ENV.fetch("INSTAGRAM_LOGIN_ENABLED", "false")) ? :not_implemented : :forbidden
        Api::ErrorRenderer.render(self, status: status, code: "instagram_unavailable", message: e.message)
      end

      def refresh
        tokens = Auth::RefreshSession.new(
          refresh_token: params.require(:refresh_token),
          request_meta: request_meta
        ).call
        render json: token_payload(tokens)
      rescue Auth::RefreshSession::InvalidRefreshToken
        Api::ErrorRenderer.render(self, status: :unauthorized, code: "invalid_refresh_token", message: "Invalid refresh token")
      end

      def logout
        authenticate_user!
        Auth::RevokeSession.new(
          user: current_user,
          session_id: params[:session_id],
          all: ActiveModel::Type::Boolean.new.cast(params[:all])
        ).call
        head :no_content
      rescue ActiveRecord::RecordNotFound
        head :not_found
      end

      private

      def authenticate_social(provider, token)
        result = Auth::ExchangeSocialToken.new(
          provider: provider,
          token: token,
          device_params: device_params,
          request_meta: request_meta
        ).call

        render json: token_payload(result.tokens).merge(
          user: UserSerializer.new(result.user).serializable_hash
        ), status: :created
      rescue Auth::Providers::Error => e
        Rails.logger.warn("Social auth failed (#{provider}): #{e.message}")
        Api::ErrorRenderer.render(self, status: :unauthorized, code: "invalid_token", message: "Invalid credentials")
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def token_payload(tokens)
        {
          access_token: tokens.access_token,
          refresh_token: tokens.refresh_token,
          expires_in: tokens.expires_in,
          token_type: "Bearer"
        }.then { |payload| JsonKeyTransform.camelize_keys(payload) }
      end

      def device_params
        params.fetch(:device, {}).permit(
          :platform, :push_token, :app_version, :os_version, :device_model, :exact_alarm_capable
        ).to_h.symbolize_keys
      end
    end
  end
end
