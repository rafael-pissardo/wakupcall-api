# frozen_string_literal: true

module LandingHelper
  LANDING_LOCALES = {
    "pt-BR" => { param: nil, hreflang: "pt-BR", label: "PT" },
    "es" => { param: "es", hreflang: "es", label: "ES" },
  }.freeze

  def landing_path_for(locale)
    locale.to_s == "es" ? landing_es_path : root_path
  end

  def landing_locale_active?(locale)
    I18n.locale.to_s == locale.to_s
  end

  def landing_data(key)
    deep_symbolize_keys(t(key))
  end

  def landing_screenshot_path(filename)
    prefix = I18n.locale.to_s == "es" ? "es/" : ""
    "/landing/screenshots/#{prefix}#{filename}"
  end

  private

  def deep_symbolize_keys(value)
    case value
    when Hash
      value.each_with_object({}) do |(key, nested), result|
        result[key.to_sym] = deep_symbolize_keys(nested)
      end
    when Array
      value.map { |item| deep_symbolize_keys(item) }
    else
      value
    end
  end
end
