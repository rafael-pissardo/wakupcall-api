# frozen_string_literal: true

module Auth
  class LinkOrMergeIdentity
    Profile = Data.define(:provider_uid, :email, :name, :avatar_url, :raw_profile)

    def initialize(profile:, provider:)
      @profile = profile
      @provider = provider
    end

    def call
      identity = AuthIdentity.find_by(provider: @provider, provider_uid: @profile.provider_uid)
      return identity.user if identity

      user = find_user_by_email || User.new
      user.assign_attributes(
        email: @profile.email,
        name: @profile.name || user.name,
        status: :active
      )
      unless user.avatar.attached?
        user.avatar_url = @profile.avatar_url || user.avatar_url
      end
      user.save!

      user.auth_identities.create!(
        provider: @provider,
        provider_uid: @profile.provider_uid,
        email: @profile.email,
        raw_profile: @profile.raw_profile
      )

      user
    end

    private

    def find_user_by_email
      return nil if @profile.email.blank?

      User.not_deleted.find_by("lower(email) = ?", @profile.email.downcase)
    end
  end
end
