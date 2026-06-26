# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Wake messages index", type: :request do
  let(:user) { create(:user) }

  it "returns owned messages ordered by most recently updated with pagination metadata" do
    older = create(:wake_message, creator: user, title: "Older")
    newer = create(:wake_message, creator: user, title: "Newer")
    create(:wake_message, creator: create(:user), title: "Other")

    older.update!(updated_at: 2.days.ago)
    newer.update!(updated_at: 1.hour.ago)

    get "/api/v1/wake_messages",
        params: { page: 1, per_page: 1 },
        headers: auth_headers(user)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"].map { |row| row["id"] }).to eq([ newer.id ])
    expect(body["meta"]).to eq(
      "page" => 1,
      "per_page" => 1,
      "total" => 2
    )

    get "/api/v1/wake_messages",
        params: { page: 2, per_page: 1 },
        headers: auth_headers(user)

    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"].map { |row| row["id"] }).to eq([ older.id ])
    expect(body["meta"]["page"]).to eq(2)
  end
end
