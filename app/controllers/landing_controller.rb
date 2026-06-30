# frozen_string_literal: true

class LandingController < ActionController::Base
  helper LandingHelper

  layout "landing"

  DEFAULT_ANDROID_DOWNLOAD_URL = "https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk"
  LANDING_LOCALES = %w[pt-BR es].freeze

  before_action :set_landing_locale

  def show
    @android_download_url = ENV.fetch("LANDING_ANDROID_DOWNLOAD_URL") {
      Landing::AndroidDownloadUrlResolver.call
    }
    @canonical_url = landing_canonical_url
    @alternate_urls = landing_alternate_urls
  end

  private

  def set_landing_locale
    locale = params[:locale].presence || "pt-BR"
    locale = "pt-BR" unless LANDING_LOCALES.include?(locale)

    I18n.locale = locale.to_sym
  end

  def landing_canonical_url
    "#{landing_base_url}#{I18n.locale.to_s == 'es' ? '/es' : ''}"
  end

  def landing_alternate_urls
    LandingHelper::LANDING_LOCALES.transform_values do |config|
      path = config[:param] ? "/#{config[:param]}" : ""
      { href: "#{landing_base_url}#{path}", hreflang: config[:hreflang] }
    end
  end

  def landing_base_url
    base = ENV.fetch("INVITE_LINK_BASE_URL") do
      host = ENV.fetch("MAILER_DEFAULT_HOST", "localhost:3000")
      protocol = Rails.env.production? ? "https" : "http"
      "#{protocol}://#{host}"
    end
    base.chomp("/")
  end
end
