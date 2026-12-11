class AddIndexToNotificationsReadAt < ActiveRecord::Migration[8.0]
  def change
    add_index :notifications, :read_at
  end
end
