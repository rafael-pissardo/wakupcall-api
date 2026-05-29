# frozen_string_literal: true

class Rack::Attack
  throttle("auth/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/api/v1/auth")
  end

  throttle("uploads/user", limit: 20, period: 1.hour) do |req|
    if req.path.match?(%r{/api/v1/wake_messages/.+/audio}) && req.post?
      req.env["warden"]&.user&.id || req.env["HTTP_AUTHORIZATION"]
    end
  end

  throttle("events/user", limit: 120, period: 1.minute) do |req|
    req.env["HTTP_AUTHORIZATION"] if req.path == "/api/v1/app_events" && req.post?
  end

  self.throttled_responder = lambda do |request|
    match_data = request.env["rack.attack.match_data"]
    now = match_data[:epoch_time]
    retry_after = match_data[:period] - (now % match_data[:period])

    [
      429,
      { "Content-Type" => "application/json", "Retry-After" => retry_after.to_s },
      [ { errors: [ { code: "rate_limited", message: "Too many requests" } ] }.to_json ]
    ]
  end
end
