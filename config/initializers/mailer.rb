# frozen_string_literal: true

module MailDelivery
  module_function

  def configured?
    ENV["SMTP_PASSWORD"].present? && ENV["MAILER_FROM"].present?
  end

  def smtp_settings
    {
      address: ENV.fetch("SMTP_ADDRESS", "smtp.resend.com"),
      port: ENV.fetch("SMTP_PORT", "587").to_i,
      user_name: ENV.fetch("SMTP_USERNAME", "resend"),
      password: ENV["SMTP_PASSWORD"],
      authentication: :plain,
      enable_starttls_auto: true,
      domain: ENV.fetch("SMTP_DOMAIN", mail_from_domain)
    }
  end

  def mail_from_domain
    ENV.fetch("MAILER_FROM", "wakupcall.app").split("@", 2).last
  end
end

Rails.application.configure do
  mailer_host = ENV.fetch("MAILER_DEFAULT_HOST", "localhost")
  mailer_protocol = Rails.env.production? ? "https" : "http"
  mailer_port = Rails.env.development? ? 3000 : nil

  config.action_mailer.default_url_options = {
    host: mailer_host,
    protocol: mailer_protocol
  }.tap { |options| options[:port] = mailer_port if mailer_port }

  if MailDelivery.configured?
    config.action_mailer.delivery_method = :smtp
    config.action_mailer.smtp_settings = MailDelivery.smtp_settings
    config.action_mailer.perform_deliveries = true
    config.action_mailer.raise_delivery_errors = MailDelivery.configured? || Rails.env.test?
  elsif Rails.env.test?
    config.action_mailer.delivery_method = :test
    config.action_mailer.perform_deliveries = true
  else
    config.action_mailer.perform_deliveries = false
  end
end
