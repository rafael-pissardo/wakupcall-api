# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::IssueTokens do
  describe "#call" do
    it "issues tokens for active users" do
      user = create(:user)

      tokens = described_class.new(user: user).call

      expect(tokens.access_token).to be_present
      expect(tokens.refresh_token).to be_present
      expect(tokens.session).to be_persisted
    end

    it "rejects suspended users" do
      user = create(:user, status: :suspended)

      expect do
        described_class.new(user: user).call
      end.to raise_error(Auth::SessionUserEligibility::IneligibleUser)
    end
  end
end
