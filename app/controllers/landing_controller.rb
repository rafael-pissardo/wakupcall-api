# frozen_string_literal: true

class LandingController < ActionController::Base
  helper LandingHelper

  layout "landing"

  ANDROID_APK_DOWNLOAD_PATH = "/download/android"
  LANDING_LOCALES = %w[ pt-BR es ].freeze

  before_action :set_landing_locale

  def show
    @android_download_url = ENV.fetch("LANDING_ANDROID_DOWNLOAD_URL") {
      landing_android_download_url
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
    ENV.fetch("INVITE_LINK_BASE_URL", request.base_url).chomp("/")
  end

  def landing_android_download_url
    if Landing::AndroidApkStorage.configured?
      "#{landing_base_url}#{ANDROID_APK_DOWNLOAD_PATH}"
    else
      Landing::AndroidDownloadUrlResolver.call
    end
  end
end
