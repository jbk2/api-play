class UpdateTypeColumnToEventTypeOnWebhookEvent < ActiveRecord::Migration[8.1]
  def change
    rename_column :webhook_events, :type, :event_type
  end
end
