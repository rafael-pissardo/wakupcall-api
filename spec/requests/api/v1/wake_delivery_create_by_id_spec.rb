# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Wake delivery create by recipient id", type: :request do
  let(:sender) { create(:user, email: "sender@example.com", name: "Sender", username: "sender") }
  let(:recipient) { create(:user, email: "friend@example.com", name: "Friend", username: "friend") }
  let(:wake_message) { create(:wake_message, creator: sender) }

  it "creates a pending request when recipient_id is provided" do
    post "/api/v1/wake_delivery_requests",
         params: {
           recipient_id: recipient.id,
           wake_message_id: wake_message.id,
           scheduled_at: 2.days.from_now.iso8601,
           timezone: "America/Sao_Paulo"
         },
         headers: auth_headers(sender)

    expect(response).to have_http_status(:created)
    body = JSON.parse(response.body)
    expect(body["recipientId"]).to eq(recipient.id)
    expect(body["status"]).to eq("pending")
  end

  it "returns not found for unknown recipient_id" do
    post "/api/v1/wake_delivery_requests",
         params: {
           recipient_id: SecureRandom.uuid,
           wake_message_id: wake_message.id,
           scheduled_at: 2.days.from_now.iso8601,
           timezone: "America/Sao_Paulo"
         },
         headers: auth_headers(sender)

    expect(response).to have_http_status(:not_found)
  end

  it "returns not found when recipient blocked sender" do
    create(:blocked_user, blocker: recipient, blocked: sender)

    post "/api/v1/wake_delivery_requests",
         params: {
           recipient_id: recipient.id,
           wake_message_id: wake_message.id,
           scheduled_at: 2.days.from_now.iso8601,
           timezone: "America/Sao_Paulo"
         },
         headers: auth_headers(sender)

    expect(response).to have_http_status(:not_found)
  end

  it "rejects sending to yourself" do
    post "/api/v1/wake_delivery_requests",
         params: {
           recipient_id: sender.id,
           wake_message_id: wake_message.id,
           scheduled_at: 2.days.from_now.iso8601,
           timezone: "America/Sao_Paulo"
         },
         headers: auth_headers(sender)

    expect(response).to have_http_status(:unprocessable_entity)
    expect(json_response.dig("errors", 0, "message")).to eq("Cannot send to yourself")
  end
end
