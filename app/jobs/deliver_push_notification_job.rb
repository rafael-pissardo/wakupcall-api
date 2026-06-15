# frozen_string_literal: true

class DeliverPushNotificationJob < ApplicationJob
  queue_as :default

  def perform(user_id:, title:, body:, data: {})
    devices = UserDevice.where(user_id: user_id).where.not(push_token: [ nil, "" ])
    if devices.empty?
      Rails.logger.info("[DeliverPushNotificationJob] no devices for user=#{user_id}")
      return
    end

    client = Fcm::Client.new
    unless client.configured?
      Rails.logger.info("[DeliverPushNotificationJob] stub user=#{user_id} title=#{title} body=#{body} data=#{data}")
      return
    end

    client.send_to_tokens(
      tokens: devices.pluck(:push_token),
      title: title,
      body: body,
      data: data
    )
  end
end
