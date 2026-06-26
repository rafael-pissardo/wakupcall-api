# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Invite landing page", type: :request do
  let(:sender) { create(:user, name: "Alice", email: "landing-sender@example.com", username: "landing_sender") }
  let(:token) { SecureRandom.urlsafe_base64(32) }
  let!(:invitation) do
    create(
      :invitation,
      sender: sender,
      recipient_email: "friend@example.com",
      token_digest: TokenDigester.digest(token)
    )
  end

  it "renders an open-in-app page for a valid invitation" do
    get "/invite/#{invitation.id}", params: { token: token }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Alice")
    expect(response.body).to include("wakupcall://invite/#{invitation.id}?token=")
  end

  it "returns not found for an expired invitation" do
    invitation.update!(expires_at: 1.day.ago)

    get "/invite/#{invitation.id}", params: { token: token }

    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("Invitation unavailable")
  end
end
