# frozen_string_literal: true

class AddUsernameToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :username, :string
    add_index :users, "lower((username)::text)", unique: true, where: "username IS NOT NULL",
                                                  name: "index_users_on_lower_username"
  end
end
