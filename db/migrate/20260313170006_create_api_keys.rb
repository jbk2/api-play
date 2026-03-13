class CreateApiKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :api_keys do |t|
      t.string :token
      t.string :name
      t.string :scopes, array: true, default: []
      t.string :revoked_at, null: true

      t.timestamps
    end
    add_index :api_keys, :token, unique: true
  end
end
