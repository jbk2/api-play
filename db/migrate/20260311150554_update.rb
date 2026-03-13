class Update < ActiveRecord::Migration[8.1]
  def change
    rename_column :bookings, :cutomer_email, :customer_email
  end
end
