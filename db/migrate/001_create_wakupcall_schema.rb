# frozen_string_literal: true

class CreateWakupcallSchema < ActiveRecord::Migration[8.0]
  def change
    enable_extension "pgcrypto" unless extension_enabled?("pgcrypto")

    create_table :users, id: :uuid do |t|
      t.string :email, null: false
      t.string :name
      t.string :avatar_url
      t.string :locale, null: false, default: "en"
      t.string :timezone, null: false, default: "UTC"
      t.integer :status, null: false, default: 0
      t.timestamps
    end
    add_index :users, "lower(email)", unique: true, name: "index_users_on_lower_email"
    add_index :users, :status

    create_table :auth_identities, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: true
      t.string :provider, null: false
      t.string :provider_uid, null: false
      t.string :email
      t.jsonb :raw_profile, null: false, default: {}
      t.timestamps
    end
    add_index :auth_identities, %i[provider provider_uid], unique: true

    create_table :user_devices, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: true
      t.string :platform, null: false
      t.string :push_token
      t.string :app_version
      t.string :os_version
      t.string :device_model
      t.boolean :exact_alarm_capable, null: false, default: false
      t.datetime :last_seen_at
      t.timestamps
    end
    add_index :user_devices, :push_token

    create_table :sessions, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: true
      t.references :user_device, foreign_key: true, type: :uuid, index: true
      t.string :refresh_token_digest, null: false
      t.datetime :expires_at, null: false
      t.datetime :revoked_at
      t.string :user_agent
      t.string :ip_address
      t.timestamps
    end
    add_index :sessions, %i[user_id revoked_at]
    add_index :sessions, :refresh_token_digest, unique: true
    add_index :sessions, :expires_at

    create_table :alarms, id: :uuid do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.string :title, null: false
      t.time :local_time, null: false
      t.string :timezone, null: false, default: "UTC"
      t.jsonb :recurrence_rule, null: false, default: {}
      t.boolean :enabled, null: false, default: true
      t.string :sound_mode, null: false, default: "default"
      t.timestamps
    end
    add_index :alarms, %i[owner_id enabled]

    create_table :wake_messages, id: :uuid do |t|
      t.references :creator, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.string :title, null: false
      t.integer :duration_seconds
      t.string :checksum
      t.timestamps
    end

    create_table :alarm_messages, id: :uuid do |t|
      t.references :alarm, null: false, foreign_key: true, type: :uuid, index: true
      t.references :wake_message, null: false, foreign_key: true, type: :uuid, index: true
      t.integer :position, null: false, default: 0
      t.boolean :sealed, null: false, default: false
      t.datetime :reveal_audio_at
      t.timestamps
    end
    add_index :alarm_messages, %i[alarm_id wake_message_id], unique: true
    add_index :alarm_messages, :reveal_audio_at

    create_table :invitations, id: :uuid do |t|
      t.references :sender, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.string :recipient_email, null: false
      t.references :recipient, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.string :token_digest, null: false
      t.integer :status, null: false, default: 0
      t.text :message
      t.datetime :expires_at
      t.timestamps
    end
    add_index :invitations, :token_digest, unique: true
    add_index :invitations, %i[sender_id recipient_email status], name: "index_invitations_on_sender_recipient_status"

    create_table :alarm_shares, id: :uuid do |t|
      t.references :alarm, null: false, foreign_key: true, type: :uuid, index: true
      t.references :sender, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.integer :status, null: false, default: 0
      t.timestamps
    end
    add_index :alarm_shares, %i[alarm_id sender_id], unique: true

    create_table :alarm_occurrences, id: :uuid do |t|
      t.references :alarm, null: false, foreign_key: true, type: :uuid, index: true
      t.datetime :triggered_at, null: false
      t.string :timezone, null: false, default: "UTC"
      t.timestamps
    end
    add_index :alarm_occurrences, %i[alarm_id triggered_at]

    create_table :alarm_acknowledgements, id: :uuid do |t|
      t.references :alarm_occurrence, null: false, foreign_key: true, type: :uuid, index: true
      t.references :user, null: false, foreign_key: true, type: :uuid, index: true
      t.integer :action, null: false
      t.datetime :acknowledged_at, null: false
      t.timestamps
    end
    add_index :alarm_acknowledgements, %i[alarm_occurrence_id user_id], unique: true

    create_table :app_events, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid, index: true
      t.string :event_type, null: false
      t.jsonb :metadata, null: false, default: {}
      t.datetime :occurred_at, null: false
      t.timestamps
    end
    add_index :app_events, %i[user_id occurred_at]
    add_index :app_events, :event_type

    create_table :blocked_users, id: :uuid do |t|
      t.references :blocker, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.references :blocked, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.timestamps
    end
    add_index :blocked_users, %i[blocker_id blocked_id], unique: true

    create_table :reports, id: :uuid do |t|
      t.references :reporter, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.string :reportable_type, null: false
      t.uuid :reportable_id, null: false
      t.string :reason, null: false
      t.text :description
      t.integer :status, null: false, default: 0
      t.timestamps
    end
    add_index :reports, %i[reportable_type reportable_id]
    add_index :reports, :status

    create_table :wake_delivery_requests, id: :uuid do |t|
      t.references :sender, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.references :recipient, null: false, foreign_key: { to_table: :users }, type: :uuid, index: true
      t.references :wake_message, null: false, foreign_key: true, type: :uuid, index: true
      t.references :recipient_alarm, foreign_key: { to_table: :alarms }, type: :uuid, index: true
      t.datetime :scheduled_at, null: false
      t.string :timezone, null: false, default: "UTC"
      t.string :status, null: false, default: "pending"
      t.datetime :reveal_audio_at
      t.timestamps
    end
    add_index :wake_delivery_requests, %i[recipient_id status]
    add_index :wake_delivery_requests, %i[sender_id status]
    add_index :wake_delivery_requests, :scheduled_at
    add_index :wake_delivery_requests, :reveal_audio_at

    create_table :active_storage_blobs, id: :uuid do |t|
      t.string :key, null: false
      t.string :filename, null: false
      t.string :content_type
      t.text :metadata
      t.string :service_name, null: false
      t.bigint :byte_size, null: false
      t.string :checksum
      t.datetime :created_at, null: false
    end
    add_index :active_storage_blobs, :key, unique: true

    create_table :active_storage_attachments, id: :uuid do |t|
      t.string :name, null: false
      t.references :record, null: false, polymorphic: true, type: :uuid, index: false
      t.references :blob, null: false, foreign_key: { to_table: :active_storage_blobs }, type: :uuid, index: true
      t.datetime :created_at, null: false
    end
    add_index :active_storage_attachments, %i[record_type record_id name blob_id],
              unique: true, name: "index_active_storage_attachments_uniqueness"

    create_table :active_storage_variant_records, id: :uuid do |t|
      t.references :blob, null: false, foreign_key: { to_table: :active_storage_blobs }, type: :uuid, index: true
      t.string :variation_digest, null: false
      t.datetime :created_at, null: false
    end
    add_index :active_storage_variant_records, %i[blob_id variation_digest], unique: true
  end
end
