# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::BuildLink do
  around do |example|
    original = ENV.to_hash.slice("INVITE_LINK_BASE_URL", "MAILER_DEFAULT_HOST")
    ENV["INVITE_LINK_BASE_URL"] = "https://api.wakupcall.app"
    ENV.delete("MAILER_DEFAULT_HOST")
    example.run
  ensure
    original.each { |key, value| value.nil? ? ENV.delete(key) : ENV[key] = value }
  end

  it "builds web and app invite links" do
    links = described_class.new(invitation_id: "abc-123", token: "secret token")

    expect(links.web_url).to eq("https://api.wakupcall.app/invite/abc-123?token=secret+token")
    expect(links.app_url).to eq("wakupcall://invite/abc-123?token=secret+token")
  end
end
