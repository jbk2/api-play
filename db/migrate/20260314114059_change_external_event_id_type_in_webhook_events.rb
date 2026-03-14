class ChangeExternalEventIdTypeInWebhookEvents < ActiveRecord::Migration[8.1]
  def change
    change_column :webhook_events, :external_event_id, :string
  end
end
