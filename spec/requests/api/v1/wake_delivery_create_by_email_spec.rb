# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Wake delivery create by email", type: :request do
  let(:sender) { create(:user, email: "sender@example.com", name: "Sender") }
  let(:recipient) { create(:user, email: "friend@example.com", name: "Friend") }
  let(:wake_message) { create(:wake_message, creator: sender) }

  it "creates a pending request when recipient_email is provided" do
    post "/api/v1/wake_delivery_requests",
         params: {
           recipient_email: recipient.email,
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

  it "returns not found for unknown recipient_email" do
    post "/api/v1/wake_delivery_requests",
         params: {
           recipient_email: "missing@example.com",
           wake_message_id: wake_message.id,
           scheduled_at: 2.days.from_now.iso8601,
           timezone: "America/Sao_Paulo"
         },
         headers: auth_headers(sender)

    expect(response).to have_http_status(:not_found)
  end
end
