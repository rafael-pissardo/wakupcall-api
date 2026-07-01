# frozen_string_literal: true

Rails.application.routes.draw do
  root "landing#show", defaults: { locale: "pt-BR" }
  get "es", to: "landing#show", defaults: { locale: "es" }, as: :landing_es

  get "up" => "rails/health#show", as: :rails_health_check
  get "download/android", to: "downloads#android", as: :android_apk_download
  get "invite/:id", to: "invites#show", as: :invite_landing

  namespace :api do
    namespace :v1 do
      get :health, to: "health#show"

      scope :auth do
        post :google, to: "auth#google"
        post :facebook, to: "auth#facebook"
        post :instagram, to: "auth#instagram"
        post :refresh, to: "auth#refresh"
        delete :logout, to: "auth#logout"
      end

      resource :me, only: %i[show update destroy], controller: "me" do
        post :avatar, action: :upload_avatar
        delete :avatar, action: :remove_avatar
      end
      get "users/lookup", to: "users#lookup"
      get "users/search", to: "users#search"
      resource :sync, only: :show, controller: "sync"

      resources :devices, only: %i[index create update destroy]
      resources :sessions, only: %i[index destroy]

      resources :alarms do
        member do
          post :enable
          post :disable
        end

        resources :messages, controller: "alarm_messages", only: %i[index create destroy]
      end

      resources :wake_messages, only: %i[index show create destroy] do
        member do
          post :audio, action: :upload_audio
        end
      end

      resources :invitations, only: %i[index create] do
        member do
          post :accept
          post :decline
        end
      end

      resources :wake_delivery_requests, only: %i[index show create destroy] do
        member do
          post :accept
          post :decline
        end
      end

      resources :alarm_shares, only: %i[index create]
      resources :app_events, only: :create
      resources :blocked_users, only: %i[create destroy]
      resources :reports, only: :create

      resources :alarm_occurrences, only: :create
      resources :alarm_occurrences, only: [] do
        resources :acknowledgements, controller: "alarm_acknowledgements", only: :create
      end
    end
  end
end
