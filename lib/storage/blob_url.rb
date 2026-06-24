# frozen_string_literal: true

module Storage
  class BlobUrl
    DEFAULT_EXPIRES_IN = 1.hour

    def self.for(attachment, expires_in: DEFAULT_EXPIRES_IN)
      return nil unless attachment.attached?

      Rails.application.routes.url_helpers.rails_blob_url(
        attachment,
        only_path: false,
        expires_in: expires_in
      )
    rescue StandardError
      nil
    end
  end
end
