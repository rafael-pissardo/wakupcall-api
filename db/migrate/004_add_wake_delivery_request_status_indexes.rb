# frozen_string_literal: true

class AddWakeDeliveryRequestStatusIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :wake_delivery_requests, %i[recipient_id status], if_not_exists: true
    add_index :wake_delivery_requests, %i[sender_id status], if_not_exists: true
  end
end
