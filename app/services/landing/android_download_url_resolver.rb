# frozen_string_literal: true

module Landing
  class AndroidDownloadUrlResolver
    REPOSITORY = "rafael-pissardo/wakupcall-android"
    CACHE_KEY = "landing/github_latest_apk_url"
    CACHE_TTL = 15.minutes
    FALLBACK_URL = "https://github.com/rafael-pissardo/wakupcall-android/releases/latest/download/wakupcall.apk"

    def self.call
      new.call
    end

    def call
      Rails.cache.fetch(CACHE_KEY, expires_in: CACHE_TTL) { resolve || FALLBACK_URL }
    end

    private

    def resolve
      response = Faraday.get(api_url) do |request|
        request.headers["Accept"] = "application/vnd.github+json"
        request.headers["User-Agent"] = "WakupCall-Landing"
        request.options.timeout = 5
        request.options.open_timeout = 5
        github_token.presence&.then { |token| request.headers["Authorization"] = "Bearer #{token}" }
      end

      return nil unless response.success?

      release = JSON.parse(response.body)
      pick_apk_asset(release.fetch("assets", []))&.fetch("browser_download_url", nil)
    rescue StandardError => e
      Rails.logger.warn("[landing] APK URL lookup failed: #{e.class}: #{e.message}")
      nil
    end

    def pick_apk_asset(assets)
      return nil if assets.blank?

      assets.find { |asset| asset["name"] == "wakupcall.apk" } ||
        assets.find { |asset| asset["name"]&.match?(/\Awakupcall-.*\.apk\z/) } ||
        assets.find { |asset| asset["name"]&.end_with?(".apk") }
    end

    def api_url
      "https://api.github.com/repos/#{REPOSITORY}/releases/latest"
    end

    def github_token
      ENV["GITHUB_TOKEN"].presence || ENV["GH_TOKEN"].presence
    end
  end
end
