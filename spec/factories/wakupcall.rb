# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    sequence(:username) { |n| "user#{n}" }
    name { "Test User" }
    locale { "en" }
    timezone { "UTC" }
    status { :active }

    trait :deleted do
      status { :deleted }
    end
  end

  factory :auth_identity do
    user
    provider { "google" }
    sequence(:provider_uid) { |n| "google-uid-#{n}" }
    email { user.email }
    raw_profile { { "sub" => provider_uid, "email" => email } }
  end

  factory :session do
    user
    refresh_token_digest { TokenDigester.digest(SecureRandom.urlsafe_base64(32)) }
    expires_at { 30.days.from_now }
  end

  factory :user_device do
    user
    platform { "android" }
    device_model { "Pixel 8" }
    app_version { "1.0.0" }
    os_version { "14" }
    exact_alarm_capable { true }
  end

  factory :alarm do
    owner factory: :user
    title { "Morning alarm" }
    local_time { "07:00:00" }
    timezone { "UTC" }
    recurrence_rule { { type: "daily" } }
    enabled { true }
    sound_mode { "default" }
  end

  factory :wake_message do
    creator factory: :user
    title { "Good morning" }
    duration_seconds { 15 }

    trait :with_audio do
      after(:create) do |message|
        message.audio.attach(
          io: StringIO.new("fake-audio"),
          filename: "message.m4a",
          content_type: "audio/m4a"
        )
      end
    end
  end

  factory :alarm_message do
    alarm
    wake_message
    position { 0 }
    sealed { false }
  end

  factory :invitation do
    sender factory: :user
    recipient_email { "friend@example.com" }
    token_digest { TokenDigester.digest(SecureRandom.urlsafe_base64(32)) }
    status { :pending }
    expires_at { 7.days.from_now }
  end

  factory :alarm_share do
    alarm
    sender factory: :user
    status { :pending }
  end

  factory :alarm_occurrence do
    alarm
    triggered_at { Time.current }
    timezone { "UTC" }
  end

  factory :alarm_acknowledgement do
    alarm_occurrence
    user { alarm_occurrence.alarm.owner }
    action { :woke_up }
    acknowledged_at { Time.current }
  end

  factory :app_event do
    user
    event_type { "app_opened" }
    metadata { {} }
    occurred_at { Time.current }
  end

  factory :blocked_user do
    blocker factory: :user
    blocked factory: :user
  end

  factory :report do
    reporter factory: :user
    association :reportable, factory: :user
    reason { "spam" }
    status { :open }
  end

  factory :wake_delivery_request do
    sender factory: :user
    recipient factory: :user
    wake_message
    scheduled_at { 2.days.from_now.change(hour: 7, min: 0) }
    timezone { "UTC" }
    status { :pending }
    reveal_audio_at { scheduled_at }

    after(:build) do |request|
      request.wake_message ||= build(:wake_message, creator: request.sender)
    end
  end
end
