# frozen_string_literal: true

Rails.application.config.after_initialize do
  dev_mode = ActiveModel::Type::Boolean.new.cast(ENV.fetch("AUTH_DEV_MODE", "false"))

  if Rails.env.production? && dev_mode
    raise "AUTH_DEV_MODE cannot be enabled in production"
  end

  if Auth::DevMode.enabled?
    Rails.logger.warn("AUTH_DEV_MODE is ON — social login accepts dev-* tokens (development only)")
  end
end
