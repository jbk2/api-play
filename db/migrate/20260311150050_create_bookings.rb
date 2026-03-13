class CreateBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :bookings do |t|
      t.integer :event_id, null: false
      t.string :cutomer_email, null: false
      t.integer :ticket_volume, null: false

      t.timestamps
    end
  end
end
