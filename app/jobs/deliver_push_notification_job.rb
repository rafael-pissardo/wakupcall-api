# frozen_string_literal: true

class DeliverPushNotificationJob < ApplicationJob
  queue_as :default

  def perform(user_id:, title:, body:, data: {})
    Rails.logger.info("[DeliverPushNotificationJob] stub user=#{user_id} title=#{title} body=#{body} data=#{data}")
    # FCM integration placeholder — requires FCM_SERVER_KEY and device push tokens
  end
end
