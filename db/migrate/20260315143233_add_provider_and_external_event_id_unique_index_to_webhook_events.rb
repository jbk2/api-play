class AddProviderAndExternalEventIdUniqueIndexToWebhookEvents < ActiveRecord::Migration[8.1]
  def change
    add_index :webhook_events, [ :provider, :external_event_id ], unique: true
  end
end
