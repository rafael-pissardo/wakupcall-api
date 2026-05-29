# frozen_string_literal: true

module Auth
  class ExchangeSocialToken
    Result = Data.define(:user, :tokens, :session)

    def initialize(provider:, token:, device_params: {}, request_meta: {})
      @provider = provider.to_s
      @token = token
      @device_params = device_params
      @request_meta = request_meta
    end

    def call
      profile = verify_profile!
      user = LinkOrMergeIdentity.new(profile: profile, provider: @provider).call
      device = register_device(user) if @device_params.present?
      tokens = IssueTokens.new(user: user, user_device: device, request_meta: @request_meta).call
      Result.new(user: user, tokens: tokens, session: tokens.session)
    end

    private

    def verify_profile!
      if Auth::DevMode.enabled? && Auth::DevMode.dev_token?(@token)
        return Providers::Dev.new(@token, provider: @provider).verify!
      end

      provider_class.new(@token).verify!
    end

    def provider_class
      case @provider
      when "google" then Providers::Google
      when "facebook" then Providers::Facebook
      when "instagram" then Providers::Instagram
      else
        raise ArgumentError, "Unknown provider: #{@provider}"
      end
    end

    def register_device(user)
      return nil if @device_params.blank?

      device = user.user_devices.find_or_initialize_by(
        platform: @device_params[:platform],
        device_model: @device_params[:device_model]
      )
      device.assign_attributes(@device_params.slice(:push_token, :app_version, :os_version, :exact_alarm_capable))
      device.last_seen_at = Time.current
      device.save!
      device
    end
  end
end
