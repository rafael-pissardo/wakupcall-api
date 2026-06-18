# frozen_string_literal: true

origins_list =
  if Rails.env.production?
    ENV.fetch("CORS_ORIGINS", "").split(",").map(&:strip).reject(&:empty?)
  else
    ENV.fetch("CORS_ORIGINS", "*").split(",").map(&:strip)
  end

if origins_list.any?
  Rails.application.config.middleware.insert_before 0, Rack::Cors do
    allow do
      origins origins_list

      resource "*",
               headers: :any,
               methods: %i[get post put patch delete options head],
               expose: %w[Authorization]
    end
  end
end
