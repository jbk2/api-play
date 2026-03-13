class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :title, null: false
      t.integer :seat_capacity, null: false
      t.integer :seat_availability, null: false

      t.timestamps
    end
  end
end
