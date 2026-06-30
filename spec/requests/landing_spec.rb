# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Landing page", type: :request do
  describe "GET /" do
    it "returns success" do
      get root_path

      expect(response).to have_http_status(:ok)
    end

    it "renders the hero headline" do
      get root_path

      expect(response.body).to include("Acorde com a voz de quem importa")
    end

    it "includes the android download CTA" do
      get root_path

      expect(response.body).to include("Baixar grátis")
    end

    it "uses the configured download URL" do
      original = ENV.fetch("LANDING_ANDROID_DOWNLOAD_URL", nil)
      ENV["LANDING_ANDROID_DOWNLOAD_URL"] = "https://example.com/app.apk"

      get root_path

      expect(response.body).to include("https://example.com/app.apk")
    ensure
      if original.nil?
        ENV.delete("LANDING_ANDROID_DOWNLOAD_URL")
      else
        ENV["LANDING_ANDROID_DOWNLOAD_URL"] = original
      end
    end

    it "includes open graph meta tags" do
      get root_path

      expect(response.body).to include('property="og:title"')
      expect(response.body).to include('property="og:image"')
    end

    it "renders the upcoming features section" do
      get root_path

      expect(response.body).to include('id="em-breve"')
      expect(response.body).to include("Em breve, ainda mais carinho")
      expect(response.body).to include("Agenda integrada")
      expect(response.body).to include("Surpresas que voltam")
      expect(response.body).to include("Lembrete para gravar")
      expect(response.body).to include("Play Store e iPhone")
    end

    it "renders the use cases section" do
      get root_path

      expect(response.body).to include('id="casos-de-uso"')
      expect(response.body).to include("Tem carinho que não cabe numa ligação")
      expect(response.body).to include("Vai lá. Você se preparou.")
      expect(response.body).to include("data-stories-carousel")
      expect(response.body).to include("data-stories-scroll-track")
    end

    it "does not break invite landing" do
      get "/invite/nonexistent"

      expect(response).to have_http_status(:not_found)
    end
  end
end
