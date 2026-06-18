# frozen_string_literal: true

module Users
  class RemoveAvatar
    def initialize(user:)
      @user = user
    end

    def call
      @user.avatar.purge if @user.avatar.attached?
      @user.update!(avatar_url: nil)
      @user
    end
  end
end
