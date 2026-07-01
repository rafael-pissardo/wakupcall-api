# frozen_string_literal: true

class DownloadsController < ActionController::Base
  def android
    redirect_to Landing::AndroidApkStorage.call, allow_other_host: true
  rescue Landing::AndroidApkStorage::Unavailable
    head :not_found
  end
end
