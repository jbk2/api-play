class AddEventForeignKeyToBookings < ActiveRecord::Migration[8.1]
  def change
    add_index :bookings, :event_id
    add_foreign_key :bookings, :events
  end
end
