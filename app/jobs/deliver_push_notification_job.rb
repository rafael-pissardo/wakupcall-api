# frozen_string_literal: true

class DeliverPushNotificationJob < ApplicationJob
  queue_as :default

  def perform(user_id:, title:, body:, data: {})
    devices = UserDevice.where(user_id: user_id).where.not(push_token: [ nil, "" ])
    if devices.empty?
      Rails.logger.info("[DeliverPushNotificationJob] no devices for user=#{user_id}")
      return
    end

    server_key = ENV["FCM_SERVER_KEY"]
    if server_key.blank?
      Rails.logger.info("[DeliverPushNotificationJob] stub user=#{user_id} title=#{title} body=#{body} data=#{data}")
      return
    end

    payload = {
      registration_ids: devices.pluck(:push_token),
      notification: { title: title, body: body },
      data: data.stringify_keys
    }

    response = Faraday.post("https://fcm.googleapis.com/fcm/send") do |req|
      req.headers["Authorization"] = "key=#{server_key}"
      req.headers["Content-Type"] = "application/json"
      req.body = payload.to_json
    end

    Rails.logger.info("[DeliverPushNotificationJob] fcm status=#{response.status} user=#{user_id}")
  end
end
