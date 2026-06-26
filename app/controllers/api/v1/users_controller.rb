# frozen_string_literal: true

module Api
  module V1
    class UsersController < BaseController
      def lookup
        authorize User, :lookup?
        user = Users::LookupByEmail.new(viewer: current_user, email: params.require(:email)).call
        render json: UserLookupSerializer.new(user).serializable_hash
      rescue Users::LookupByEmail::NotFound => e
        Api::ErrorRenderer.render(self, status: :not_found, code: "not_found", message: e.message)
      rescue ActionController::ParameterMissing
        Api::ErrorRenderer.render(
          self,
          status: :unprocessable_entity,
          code: "invalid_request",
          message: "email is required",
          field: "email"
        )
      end

      def search
        authorize User, :search?
        users = Users::Search.new(
          viewer: current_user,
          query: params.require(:q),
          limit: params[:limit]
        ).call
        render json: { data: UserLookupSerializer.new(users).serializable_hash }
      rescue ActionController::ParameterMissing
        Api::ErrorRenderer.render(
          self,
          status: :unprocessable_entity,
          code: "invalid_request",
          message: "q is required",
          field: "q"
        )
      end
    end
  end
end
