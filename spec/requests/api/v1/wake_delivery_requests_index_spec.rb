# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Wake delivery requests index", type: :request do
  let(:sender) { create(:user, email: "sender@example.com", name: "Sender") }
  let(:recipient) { create(:user, email: "recipient@example.com", name: "Recipient") }
  let(:wake_message) { create(:wake_message, creator: sender) }

  it "filters received requests and sorts pending first, then most recent" do
    older_pending = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 2.days.from_now,
      status: :pending
    )
    accepted = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 4.days.from_now,
      status: :accepted
    )
    newer_pending = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 3.days.from_now,
      status: :pending
    )

    get "/api/v1/wake_delivery_requests",
        params: { role: "received", direction: "desc", page: 1, per_page: 10 },
        headers: auth_headers(recipient)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"].map { |row| row["id"] }).to eq([ newer_pending.id, older_pending.id, accepted.id ])
    expect(body["meta"]["total"]).to eq(3)
    expect(body["meta"]["per_page"]).to eq(10)
  end

  it "filters sent requests with pagination metadata" do
    create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 2.days.from_now,
      status: :pending
    )

    get "/api/v1/wake_delivery_requests",
        params: { role: "sent", direction: "desc", page: 1, per_page: 10 },
        headers: auth_headers(sender)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"].size).to eq(1)
    expect(body["meta"]["total"]).to eq(1)
  end

  it "does not expose sent deliveries to the sender under received role" do
    delivery = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 2.days.from_now,
      status: :pending
    )

    get "/api/v1/wake_delivery_requests",
        params: { role: "received", status: "pending", direction: "desc", per_page: 10 },
        headers: auth_headers(sender)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"].map { |row| row["id"] }).to eq([])
    expect(body["meta"]["total"]).to eq(0)
    expect(body["data"].map { |row| row["id"] }).not_to include(delivery.id)
  end

  it "filters pending received requests" do
    pending = create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 2.days.from_now,
      status: :pending
    )
    create(
      :wake_delivery_request,
      sender: sender,
      recipient: recipient,
      wake_message: wake_message,
      scheduled_at: 3.days.from_now,
      status: :accepted
    )

    get "/api/v1/wake_delivery_requests",
        params: { role: "received", status: "pending", direction: "desc", per_page: 10 },
        headers: auth_headers(recipient)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"].map { |row| row["id"] }).to eq([ pending.id ])
    expect(body["meta"]["total"]).to eq(1)
  end
end
