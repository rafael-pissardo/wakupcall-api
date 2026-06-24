# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::RefreshSession do
  describe "#call" do
    it "rotates refresh tokens for active users" do
      user = create(:user)
      refresh_token = SecureRandom.urlsafe_base64(32)
      create(:session, user: user, refresh_token_digest: TokenDigester.digest(refresh_token))

      tokens = described_class.new(refresh_token: refresh_token).call

      expect(tokens.access_token).to be_present
      expect(tokens.refresh_token).not_to eq(refresh_token)
    end

    it "rejects refresh for suspended users" do
      user = create(:user, status: :suspended)
      refresh_token = SecureRandom.urlsafe_base64(32)
      create(:session, user: user, refresh_token_digest: TokenDigester.digest(refresh_token))

      expect do
        described_class.new(refresh_token: refresh_token).call
      end.to raise_error(Auth::RefreshSession::InvalidRefreshToken)
    end

    it "rejects missing refresh tokens" do
      expect do
        described_class.new(refresh_token: nil).call
      end.to raise_error(Auth::RefreshSession::InvalidRefreshToken)
    end
  end
end
