# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Alarms", type: :request do
  let(:user) { create(:user) }

  describe "GET /api/v1/alarms" do
    it "returns owned alarms" do
      alarm = create(:alarm, owner: user)
      create(:alarm) # other user

      get "/api/v1/alarms", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = json_response["data"].map { |a| a["id"] }
      expect(ids).to eq([ alarm.id ])
    end
  end

  describe "POST /api/v1/alarms" do
    it "creates an alarm" do
      post "/api/v1/alarms",
           params: {
             title: "Wake up",
             local_time: "06:30:00",
             timezone: "America/Sao_Paulo",
             recurrence_rule: { type: "daily" }
           },
           headers: auth_headers(user)

      expect(response).to have_http_status(:created)
      expect(json_response["title"]).to eq("Wake up")
    end
  end

  describe "GET /api/v1/alarms/:id" do
    it "returns 404 for another users alarm" do
      alarm = create(:alarm)

      get "/api/v1/alarms/#{alarm.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
    end
  end
end
