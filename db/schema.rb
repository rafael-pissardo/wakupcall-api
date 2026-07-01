# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 4) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "active_storage_attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.uuid "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "idx_on_blob_id_variation_digest_f36bede0d9", unique: true
    t.index ["blob_id"], name: "index_active_storage_variant_records_on_blob_id"
  end

  create_table "alarm_acknowledgements", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "acknowledged_at", null: false
    t.integer "action", null: false
    t.uuid "alarm_occurrence_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["alarm_occurrence_id", "user_id"], name: "idx_on_alarm_occurrence_id_user_id_699e8da539", unique: true
    t.index ["alarm_occurrence_id"], name: "index_alarm_acknowledgements_on_alarm_occurrence_id"
    t.index ["user_id"], name: "index_alarm_acknowledgements_on_user_id"
  end

  create_table "alarm_messages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "alarm_id", null: false
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.datetime "reveal_audio_at"
    t.boolean "sealed", default: false, null: false
    t.datetime "updated_at", null: false
    t.uuid "wake_message_id", null: false
    t.index ["alarm_id", "wake_message_id"], name: "index_alarm_messages_on_alarm_id_and_wake_message_id", unique: true
    t.index ["alarm_id"], name: "index_alarm_messages_on_alarm_id"
    t.index ["reveal_audio_at"], name: "index_alarm_messages_on_reveal_audio_at"
    t.index ["wake_message_id"], name: "index_alarm_messages_on_wake_message_id"
  end

  create_table "alarm_occurrences", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "alarm_id", null: false
    t.datetime "created_at", null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "triggered_at", null: false
    t.datetime "updated_at", null: false
    t.index ["alarm_id", "triggered_at"], name: "index_alarm_occurrences_on_alarm_id_and_triggered_at"
    t.index ["alarm_id"], name: "index_alarm_occurrences_on_alarm_id"
  end

  create_table "alarm_shares", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "alarm_id", null: false
    t.datetime "created_at", null: false
    t.uuid "sender_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["alarm_id", "sender_id"], name: "index_alarm_shares_on_alarm_id_and_sender_id", unique: true
    t.index ["alarm_id"], name: "index_alarm_shares_on_alarm_id"
    t.index ["sender_id"], name: "index_alarm_shares_on_sender_id"
  end

  create_table "alarms", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.time "local_time", null: false
    t.uuid "owner_id", null: false
    t.jsonb "recurrence_rule", default: {}, null: false
    t.string "sound_mode", default: "default", null: false
    t.string "timezone", default: "UTC", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id", "enabled"], name: "index_alarms_on_owner_id_and_enabled"
    t.index ["owner_id"], name: "index_alarms_on_owner_id"
  end

  create_table "app_events", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_type", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["event_type"], name: "index_app_events_on_event_type"
    t.index ["user_id", "occurred_at"], name: "index_app_events_on_user_id_and_occurred_at"
    t.index ["user_id"], name: "index_app_events_on_user_id"
  end

  create_table "auth_identities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "provider", null: false
    t.string "provider_uid", null: false
    t.jsonb "raw_profile", default: {}, null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["provider", "provider_uid"], name: "index_auth_identities_on_provider_and_provider_uid", unique: true
    t.index ["user_id"], name: "index_auth_identities_on_user_id"
  end

  create_table "blocked_users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blocked_id", null: false
    t.uuid "blocker_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blocked_id"], name: "index_blocked_users_on_blocked_id"
    t.index ["blocker_id", "blocked_id"], name: "index_blocked_users_on_blocker_id_and_blocked_id", unique: true
    t.index ["blocker_id"], name: "index_blocked_users_on_blocker_id"
  end

  create_table "invitations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.text "message"
    t.string "recipient_email", null: false
    t.uuid "recipient_id"
    t.uuid "sender_id", null: false
    t.integer "status", default: 0, null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["recipient_id"], name: "index_invitations_on_recipient_id"
    t.index ["sender_id", "recipient_email", "status"], name: "index_invitations_on_sender_recipient_status"
    t.index ["sender_id"], name: "index_invitations_on_sender_id"
    t.index ["token_digest"], name: "index_invitations_on_token_digest", unique: true
  end

  create_table "reports", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "reason", null: false
    t.uuid "reportable_id", null: false
    t.string "reportable_type", null: false
    t.uuid "reporter_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["reportable_type", "reportable_id"], name: "index_reports_on_reportable_type_and_reportable_id"
    t.index ["reporter_id"], name: "index_reports_on_reporter_id"
    t.index ["status"], name: "index_reports_on_status"
  end

  create_table "sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "ip_address"
    t.string "refresh_token_digest", null: false
    t.datetime "revoked_at"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.uuid "user_device_id"
    t.uuid "user_id", null: false
    t.index ["expires_at"], name: "index_sessions_on_expires_at"
    t.index ["refresh_token_digest"], name: "index_sessions_on_refresh_token_digest", unique: true
    t.index ["user_device_id"], name: "index_sessions_on_user_device_id"
    t.index ["user_id", "revoked_at"], name: "index_sessions_on_user_id_and_revoked_at"
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "user_devices", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "app_version"
    t.datetime "created_at", null: false
    t.string "device_model"
    t.boolean "exact_alarm_capable", default: false, null: false
    t.datetime "last_seen_at"
    t.string "os_version"
    t.string "platform", null: false
    t.string "push_token"
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["push_token"], name: "index_user_devices_on_push_token"
    t.index ["user_id"], name: "index_user_devices_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "locale", default: "en", null: false
    t.string "name"
    t.integer "status", default: 0, null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "updated_at", null: false
    t.string "username"
    t.index "lower((email)::text)", name: "index_users_on_lower_email", unique: true
    t.index "lower((username)::text)", name: "index_users_on_lower_username", unique: true, where: "(username IS NOT NULL)"
    t.index ["status"], name: "index_users_on_status"
  end

  create_table "wake_delivery_requests", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "recipient_alarm_id"
    t.uuid "recipient_id", null: false
    t.datetime "reveal_audio_at"
    t.datetime "scheduled_at", null: false
    t.uuid "sender_id", null: false
    t.string "status", default: "pending", null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "updated_at", null: false
    t.uuid "wake_message_id", null: false
    t.index ["recipient_alarm_id"], name: "index_wake_delivery_requests_on_recipient_alarm_id"
    t.index ["recipient_id", "status"], name: "index_wake_delivery_requests_on_recipient_id_and_status"
    t.index ["recipient_id"], name: "index_wake_delivery_requests_on_recipient_id"
    t.index ["reveal_audio_at"], name: "index_wake_delivery_requests_on_reveal_audio_at"
    t.index ["scheduled_at"], name: "index_wake_delivery_requests_on_scheduled_at"
    t.index ["sender_id", "status"], name: "index_wake_delivery_requests_on_sender_id_and_status"
    t.index ["sender_id"], name: "index_wake_delivery_requests_on_sender_id"
    t.index ["wake_message_id"], name: "index_wake_delivery_requests_on_wake_message_id"
  end

  create_table "wake_messages", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "checksum"
    t.datetime "created_at", null: false
    t.uuid "creator_id", null: false
    t.integer "duration_seconds"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["creator_id"], name: "index_wake_messages_on_creator_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "alarm_acknowledgements", "alarm_occurrences"
  add_foreign_key "alarm_acknowledgements", "users"
  add_foreign_key "alarm_messages", "alarms"
  add_foreign_key "alarm_messages", "wake_messages"
  add_foreign_key "alarm_occurrences", "alarms"
  add_foreign_key "alarm_shares", "alarms"
  add_foreign_key "alarm_shares", "users", column: "sender_id"
  add_foreign_key "alarms", "users", column: "owner_id"
  add_foreign_key "app_events", "users"
  add_foreign_key "auth_identities", "users"
  add_foreign_key "blocked_users", "users", column: "blocked_id"
  add_foreign_key "blocked_users", "users", column: "blocker_id"
  add_foreign_key "invitations", "users", column: "recipient_id"
  add_foreign_key "invitations", "users", column: "sender_id"
  add_foreign_key "reports", "users", column: "reporter_id"
  add_foreign_key "sessions", "user_devices"
  add_foreign_key "sessions", "users"
  add_foreign_key "user_devices", "users"
  add_foreign_key "wake_delivery_requests", "alarms", column: "recipient_alarm_id"
  add_foreign_key "wake_delivery_requests", "users", column: "recipient_id"
  add_foreign_key "wake_delivery_requests", "users", column: "sender_id"
  add_foreign_key "wake_delivery_requests", "wake_messages"
  add_foreign_key "wake_messages", "users", column: "creator_id"
end
