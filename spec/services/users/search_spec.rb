# frozen_string_literal: true

require "rails_helper"

RSpec.describe Users::Search do
  let(:viewer) { create(:user, email: "viewer@example.com", username: "viewer") }
  let!(:maria) { create(:user, email: "maria@example.com", username: "maria", name: "Maria") }
  let!(:marcus) { create(:user, email: "marcus@example.com", username: "marcus", name: "Marcus") }

  it "returns users matching username prefix" do
    results = described_class.new(viewer: viewer, query: "mar").call

    expect(results).to contain_exactly(maria, marcus)
  end

  it "strips @ from query" do
    results = described_class.new(viewer: viewer, query: "@maria").call

    expect(results).to eq([ maria ])
  end

  it "excludes the viewer" do
    viewer.update!(username: "marviewer")

    results = described_class.new(viewer: viewer, query: "mar").call

    expect(results).not_to include(viewer)
  end

  it "excludes blocked users" do
    create(:blocked_user, blocker: viewer, blocked: maria)

    results = described_class.new(viewer: viewer, query: "mar").call

    expect(results).to eq([ marcus ])
  end

  it "returns empty for short queries" do
    results = described_class.new(viewer: viewer, query: "m").call

    expect(results).to eq([])
  end

  it "respects limit" do
    results = described_class.new(viewer: viewer, query: "mar", limit: 1).call

    expect(results.size).to eq(1)
  end
end
