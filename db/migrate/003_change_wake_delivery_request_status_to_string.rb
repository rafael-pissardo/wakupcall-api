# frozen_string_literal: true

class ChangeWakeDeliveryRequestStatusToString < ActiveRecord::Migration[8.1]
  STATUS_FROM_INTEGER = {
    0 => "pending",
    1 => "accepted",
    2 => "declined",
    3 => "expired",
    4 => "delivered",
    5 => "cancelled"
  }.freeze

  STATUS_TO_INTEGER = STATUS_FROM_INTEGER.invert.freeze

  def up
    add_column :wake_delivery_requests, :status_string, :string

    STATUS_FROM_INTEGER.each do |integer, string|
      execute <<~SQL.squish
        UPDATE wake_delivery_requests
        SET status_string = '#{string}'
        WHERE status = #{integer}
      SQL
    end

    remove_column :wake_delivery_requests, :status
    rename_column :wake_delivery_requests, :status_string, :status
    change_column_default :wake_delivery_requests, :status, from: nil, to: "pending"
    change_column_null :wake_delivery_requests, :status, false

    add_index :wake_delivery_requests, %i[recipient_id status]
    add_index :wake_delivery_requests, %i[sender_id status]
  end

  def down
    remove_index :wake_delivery_requests, column: %i[recipient_id status]
    remove_index :wake_delivery_requests, column: %i[sender_id status]

    add_column :wake_delivery_requests, :status_integer, :integer

    STATUS_TO_INTEGER.each do |string, integer|
      execute <<~SQL.squish
        UPDATE wake_delivery_requests
        SET status_integer = #{integer}
        WHERE status = '#{string}'
      SQL
    end

    remove_column :wake_delivery_requests, :status
    rename_column :wake_delivery_requests, :status_integer, :status
    change_column_default :wake_delivery_requests, :status, from: nil, to: 0
    change_column_null :wake_delivery_requests, :status, false

    add_index :wake_delivery_requests, %i[recipient_id status]
    add_index :wake_delivery_requests, %i[sender_id status]
  end
end
