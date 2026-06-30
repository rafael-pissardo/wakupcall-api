# frozen_string_literal: true

require "rails_helper"

RSpec.describe Invitations::BuildLink do
  around do |example|
    original_invite = ENV.fetch("INVITE_LINK_BASE_URL", nil)
    original_mailer = ENV.fetch("MAILER_DEFAULT_HOST", nil)
    ENV["INVITE_LINK_BASE_URL"] = "https://api.wakupcall.app"
    ENV.delete("MAILER_DEFAULT_HOST")
    example.run
  ensure
    if original_invite.nil?
      ENV.delete("INVITE_LINK_BASE_URL")
    else
      ENV["INVITE_LINK_BASE_URL"] = original_invite
    end

    if original_mailer.nil?
      ENV.delete("MAILER_DEFAULT_HOST")
    else
      ENV["MAILER_DEFAULT_HOST"] = original_mailer
    end
  end

  it "builds web and app invite links" do
    links = described_class.new(invitation_id: "abc-123", token: "secret token")

    expect(links.web_url).to eq("https://api.wakupcall.app/invite/abc-123?token=secret+token")
    expect(links.app_url).to eq("wakupcall://invite/abc-123?token=secret+token")
  end
end
