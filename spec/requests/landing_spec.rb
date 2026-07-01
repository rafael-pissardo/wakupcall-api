# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Landing page", type: :request do
  before do
    Rails.cache.clear
    ENV.delete("INVITE_LINK_BASE_URL")
    stub_request(:get, "https://api.github.com/repos/rafael-pissardo/wakupcall-android/releases/latest")
      .to_return(status: 404)
  end

  describe "GET /" do
    it "returns success" do
      get root_path

      expect(response).to have_http_status(:ok)
    end

    it "renders the hero headline in Portuguese" do
      get root_path

      expect(response.body).to include("Acorde com a voz de quem importa")
      expect(response.body).to include('lang="pt-BR"')
    end

    it "includes the android download CTA" do
      get root_path

      expect(response.body).to include("Baixar grátis")
    end

    it "points download CTA to the API endpoint when object storage is configured" do
      allow(Landing::AndroidApkStorage).to receive(:configured?).and_return(true)

      get root_path

      expect(response.body).to include('href="http://www.example.com/download/android"')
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

    it "resolves the latest GitHub APK asset when env override is absent" do
      allow(Landing::AndroidApkStorage).to receive(:configured?).and_return(false)
      stub_request(:get, "https://api.github.com/repos/rafael-pissardo/wakupcall-android/releases/latest")
        .to_return(
          status: 200,
          headers: { "Content-Type" => "application/json" },
          body: {
            tag_name: "v2.10.3",
            assets: [
              {
                name: "wakupcall-v2.10.3.apk",
                browser_download_url: "https://github.com/rafael-pissardo/wakupcall-android/releases/download/v2.10.3/wakupcall-v2.10.3.apk"
              }
            ]
          }.to_json
        )

      original = ENV.fetch("LANDING_ANDROID_DOWNLOAD_URL", nil)
      ENV.delete("LANDING_ANDROID_DOWNLOAD_URL")

      get root_path

      expect(response.body).to include(
        "https://github.com/rafael-pissardo/wakupcall-android/releases/download/v2.10.3/wakupcall-v2.10.3.apk"
      )
    ensure
      if original.nil?
        ENV.delete("LANDING_ANDROID_DOWNLOAD_URL")
      else
        ENV["LANDING_ANDROID_DOWNLOAD_URL"] = original
      end
    end

    it "includes open graph meta tags and hreflang alternates" do
      get root_path

      expect(response.body).to include('property="og:title"')
      expect(response.body).to include('property="og:image"')
      expect(response.body).to include('hreflang="pt-BR"')
      expect(response.body).to include('hreflang="es"')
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

    it "renders the security section" do
      get root_path

      expect(response.body).to include('id="seguranca"')
      expect(response.body).to include("Segurança em primeiro lugar")
      expect(response.body).to include("Surpresa de verdade, com respeito")
      expect(response.body).to include("Autorização explícita")
      expect(response.body).to include('href="#seguranca"')
    end

    it "renders the use cases section" do
      get root_path

      expect(response.body).to include('id="casos-de-uso"')
      expect(response.body).to include("Tem carinho que não cabe numa ligação")
      expect(response.body).to include("Vai lá. Você se preparou.")
      expect(response.body).to include("data-stories-carousel")
      expect(response.body).to include("data-stories-prev")
    end

    it "does not break invite landing" do
      get "/invite/nonexistent"

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /es" do
    it "returns success" do
      get landing_es_path

      expect(response).to have_http_status(:ok)
    end

    it "renders the hero headline in Spanish" do
      get landing_es_path

      expect(response.body).to include("Despierta con la voz de quien importa")
      expect(response.body).to include('lang="es"')
    end

    it "includes Spanish navigation and download CTA" do
      get landing_es_path

      expect(response.body).to include("Seguridad")
      expect(response.body).to include("Descargar gratis")
      expect(response.body).to include('href="/es"')
      expect(response.body).to include('href="/"')
    end

    it "uses a Spanish canonical URL" do
      get landing_es_path

      expect(response.body).to include('rel="canonical" href="http://www.example.com/es"')
    end

    it "serves Spanish showcase screenshots" do
      get landing_es_path

      expect(response.body).to include("/landing/screenshots/es/onboarding.png")
      expect(response.body).to include("/landing/screenshots/es/schedule.png")
    end
  end
end
