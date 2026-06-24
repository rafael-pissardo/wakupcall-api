# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Invitations", type: :request do
  let(:sender) { create(:user, email: "sender@example.com") }
  let(:recipient) { create(:user, email: "friend@example.com") }
  let(:token) { SecureRandom.urlsafe_base64(32) }
  let!(:invitation) do
    create(
      :invitation,
      sender: sender,
      recipient_email: recipient.email,
      token_digest: TokenDigester.digest(token)
    )
  end

  describe "POST /api/v1/invitations/:id/accept" do
    it "accepts when recipient and token match" do
      post "/api/v1/invitations/#{invitation.id}/accept",
           params: { token: token },
           headers: auth_headers(recipient)

      expect(response).to have_http_status(:ok)
      expect(invitation.reload).to be_accepted
    end

    it "returns not found for a different user" do
      stranger = create(:user, email: "stranger@example.com")

      post "/api/v1/invitations/#{invitation.id}/accept",
           params: { token: token },
           headers: auth_headers(stranger)

      expect(response).to have_http_status(:not_found)
      expect(invitation.reload).to be_pending
    end

    it "returns unprocessable entity for an invalid token" do
      post "/api/v1/invitations/#{invitation.id}/accept",
           params: { token: "wrong-token" },
           headers: auth_headers(recipient)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response.dig("errors", 0, "code")).to eq("invalid_invitation")
    end

    it "returns not found for expired invitations" do
      invitation.update!(expires_at: 1.day.ago)

      post "/api/v1/invitations/#{invitation.id}/accept",
           params: { token: token },
           headers: auth_headers(recipient)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/invitations/:id/decline" do
    it "allows the intended recipient to decline" do
      post "/api/v1/invitations/#{invitation.id}/decline", headers: auth_headers(recipient)

      expect(response).to have_http_status(:no_content)
      expect(invitation.reload).to be_declined
    end

    it "returns not found for a different user" do
      stranger = create(:user, email: "stranger@example.com")

      post "/api/v1/invitations/#{invitation.id}/decline", headers: auth_headers(stranger)

      expect(response).to have_http_status(:not_found)
    end
  end
end
