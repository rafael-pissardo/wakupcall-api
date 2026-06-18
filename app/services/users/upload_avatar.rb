# frozen_string_literal: true

module Users
  class UploadAvatar
    def initialize(user:, avatar:)
      @user = user
      @avatar = avatar
    end

    def call
      @user.avatar.purge if @user.avatar.attached?
      @user.avatar.attach(@avatar)
      @user.save!
      @user.sync_avatar_url!
      @user
    end
  end
end
