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

      def upload_avatar
        authorize current_user, :upload_avatar?
        user = Users::UploadAvatar.new(user: current_user, avatar: params.require(:avatar)).call
        render json: UserSerializer.new(user).serializable_hash
      rescue ActiveRecord::RecordInvalid => e
        Api::ErrorRenderer.render_validation_errors(self, e.record)
      end

      def remove_avatar
        authorize current_user, :remove_avatar?
        user = Users::RemoveAvatar.new(user: current_user).call
        render json: UserSerializer.new(user).serializable_hash
      end

      private

      def me_params
        params.permit(:name, :username, :locale, :timezone)
      end
    end
  end
end
