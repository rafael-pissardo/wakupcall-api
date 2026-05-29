# frozen_string_literal: true

module Api
  module V1
    class MeController < BaseController
      def show
        authorize current_user, :show?
        render json: UserSerializer.new(current_user).serializable_hash
      end

      def update
        authorize current_user, :update?
        if current_user.update(me_params)
          render json: UserSerializer.new(current_user).serializable_hash
        else
          Api::ErrorRenderer.render_validation_errors(self, current_user)
        end
      end

      def destroy
        authorize current_user, :destroy?
        current_user.soft_delete!
        head :no_content
      end

      private

      def me_params
        params.permit(:name, :locale, :timezone)
      end
    end
  end
end
