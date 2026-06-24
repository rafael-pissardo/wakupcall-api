# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::Accept do
  let(:recipient) { create(:user, email: "friend@example.com") }
  let(:token) { SecureRandom.urlsafe_base64(32) }
  let!(:invitation) do
    create(
      :invitation,
      sender: create(:user),
      recipient_email: recipient.email,
      token_digest: TokenDigester.digest(token)
    )
  end

  it "accepts a valid invitation" do
    result = described_class.new(user: recipient, invitation: invitation, token: token).call

    expect(result).to be_accepted
    expect(result.recipient).to eq(recipient)
  end

  it "rejects an invalid token" do
    expect do
      described_class.new(user: recipient, invitation: invitation, token: "wrong-token").call
    end.to raise_error(Invitations::Accept::InvalidToken)
  end
end
