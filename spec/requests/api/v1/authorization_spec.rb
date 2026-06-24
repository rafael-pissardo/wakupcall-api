# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1 authorization (IDOR)", type: :request do
  let(:user) { create(:user) }
  let(:other) { create(:user) }

  describe "alarms" do
    it "lists only owned alarms" do
      own = create(:alarm, owner: user)
      create(:alarm, owner: other)

      get "/api/v1/alarms", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response["data"].map { |row| row["id"] }
      expect(ids).to eq([ own.id ])
    end

    it "returns 404 when showing another user's alarm" do
      alarm = create(:alarm, owner: other)

      get "/api/v1/alarms/#{alarm.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when updating another user's alarm" do
      alarm = create(:alarm, owner: other)

      patch "/api/v1/alarms/#{alarm.id}",
            params: { title: "Hacked" },
            headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when deleting another user's alarm" do
      alarm = create(:alarm, owner: other)

      delete "/api/v1/alarms/#{alarm.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "wake delivery requests" do
    let(:wake_message) { create(:wake_message, creator: other) }

    it "does not list deliveries unrelated to the user" do
      unrelated = create(
        :wake_delivery_request,
        sender: other,
        recipient: create(:user),
        wake_message: wake_message,
      )

      get "/api/v1/wake_delivery_requests",
          params: { role: "received", direction: "desc" },
          headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response["data"].map { |row| row["id"] }
      expect(ids).not_to include(unrelated.id)
    end

    it "returns 404 when showing another user's delivery" do
      delivery = create(
        :wake_delivery_request,
        sender: other,
        recipient: create(:user),
        wake_message: wake_message,
      )

      get "/api/v1/wake_delivery_requests/#{delivery.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when a non-recipient tries to accept" do
      recipient = create(:user)
      delivery = create(
        :wake_delivery_request,
        sender: other,
        recipient: recipient,
        wake_message: wake_message,
      )

      post "/api/v1/wake_delivery_requests/#{delivery.id}/accept", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when a non-recipient tries to decline" do
      recipient = create(:user)
      delivery = create(
        :wake_delivery_request,
        sender: other,
        recipient: recipient,
        wake_message: wake_message,
      )

      post "/api/v1/wake_delivery_requests/#{delivery.id}/decline", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "wake messages" do
    it "lists only owned wake messages" do
      own = create(:wake_message, creator: user)
      create(:wake_message, creator: other)

      get "/api/v1/wake_messages", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response["data"].map { |row| row["id"] }
      expect(ids).to eq([ own.id ])
    end

    it "returns 404 when showing another user's wake message" do
      message = create(:wake_message, creator: other)

      get "/api/v1/wake_messages/#{message.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 when deleting another user's wake message" do
      message = create(:wake_message, creator: other)

      delete "/api/v1/wake_messages/#{message.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "sync" do
    it "does not include another user's alarms or wake messages" do
      create(:alarm, owner: other, title: "Other alarm")
      create(:wake_message, creator: other, title: "Other message")

      get "/api/v1/sync", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      body = json_response
      alarm_titles = body.fetch("alarms").map { |row| row["title"] }
      message_titles = body.fetch("wakeMessages").map { |row| row["title"] }
      expect(alarm_titles).not_to include("Other alarm")
      expect(message_titles).not_to include("Other message")
    end

    it "does not include another user's delivery requests in sync" do
      own_message = create(:wake_message, creator: user)
      sent = create(
        :wake_delivery_request,
        sender: user,
        recipient: create(:user),
        wake_message: own_message,
      )
      create(
        :wake_delivery_request,
        sender: other,
        recipient: create(:user),
        wake_message: create(:wake_message, creator: other),
      )

      get "/api/v1/sync", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response.fetch("wakeDeliveryRequests").map { |row| row["id"] }
      expect(ids).to eq([ sent.id ])
    end
  end

  describe "devices" do
    it "lists only the current user's devices" do
      own = create(:user_device, user: user)
      create(:user_device, user: other)

      get "/api/v1/devices", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response.map { |row| row["id"] }
      expect(ids).to eq([ own.id ])
    end

    it "returns 404 when deleting another user's device" do
      device = create(:user_device, user: other)

      delete "/api/v1/devices/#{device.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "sessions" do
    it "lists only the current user's sessions" do
      own = create(:session, user: user)
      create(:session, user: other)

      get "/api/v1/sessions", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response.map { |row| row["id"] }
      expect(ids).to eq([ own.id ])
    end

    it "returns 404 when revoking another user's session" do
      session = create(:session, user: other)

      delete "/api/v1/sessions/#{session.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "me" do
    it "returns the authenticated user profile" do
      get "/api/v1/me", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      expect(json_response["id"]).to eq(user.id)
      expect(json_response["id"]).not_to eq(other.id)
    end

    it "returns 401 without authentication" do
      get "/api/v1/me"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
