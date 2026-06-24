# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Me avatar", type: :request do
  let(:user) { create(:user) }

  describe "POST /api/v1/me/avatar" do
    def jpeg_upload(content: "fake-jpeg")
      Rack::Test::UploadedFile.new(
        StringIO.new(content),
        "image/jpeg",
        original_filename: "avatar.jpg"
      )
    end

    it "uploads a JPEG avatar and returns the user with avatarUrl" do
      post "/api/v1/me/avatar",
           params: { avatar: jpeg_upload },
           headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      body = json_response
      expect(body["avatarUrl"]).to be_present
      expect(body["avatarUrl"]).to include("/rails/active_storage/blobs/")
      expect(user.reload.avatar).to be_attached
      expect(user.avatar_url).to include("/rails/active_storage/blobs/")
    end

    it "returns validation errors for unsupported content types" do
      png = Rack::Test::UploadedFile.new(
        StringIO.new("fake-png"),
        "image/png",
        original_filename: "avatar.png"
      )

      post "/api/v1/me/avatar",
           params: { avatar: png },
           headers: auth_headers(user)

      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_response["errors"]).to be_present
    end

    it "requires authentication" do
      post "/api/v1/me/avatar", params: { avatar: jpeg_upload }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /api/v1/me/avatar" do
    it "removes the avatar and returns the user with a null avatarUrl" do
      user.avatar.attach(
        io: StringIO.new("fake-jpeg"),
        filename: "avatar.jpg",
        content_type: "image/jpeg"
      )
      user.sync_avatar_url!

      delete "/api/v1/me/avatar", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      expect(json_response["avatarUrl"]).to be_nil
      expect(user.reload.avatar).not_to be_attached
      expect(user.avatar_url).to be_nil
    end

    it "requires authentication" do
      delete "/api/v1/me/avatar"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
