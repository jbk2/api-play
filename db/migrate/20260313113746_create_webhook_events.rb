class CreateWebhookEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :webhook_events do |t|
      t.integer :external_event_id
      t.string :provider
      t.string :type
      t.jsonb :payload
      t.string :status, null: true
      t.string :error_message, null: true

      t.timestamps
    end
    add_index :webhook_events, :external_event_id
  end
end
