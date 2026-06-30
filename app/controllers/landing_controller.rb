# frozen_string_literal: true

class LandingController < ActionController::Base
  layout "landing"

  DEFAULT_ANDROID_DOWNLOAD_URL = "https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk"

  def show
    @android_download_url = ENV.fetch("LANDING_ANDROID_DOWNLOAD_URL", DEFAULT_ANDROID_DOWNLOAD_URL)
    @canonical_url = landing_canonical_url
  end

  private

  def landing_canonical_url
    base = ENV.fetch("INVITE_LINK_BASE_URL") do
      host = ENV.fetch("MAILER_DEFAULT_HOST", "localhost:3000")
      protocol = Rails.env.production? ? "https" : "http"
      "#{protocol}://#{host}"
    end
    base.chomp("/")
  end
end
