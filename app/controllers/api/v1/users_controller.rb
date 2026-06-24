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
    end
  end
end
