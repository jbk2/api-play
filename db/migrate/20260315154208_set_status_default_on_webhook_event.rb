class SetStatusDefaultOnWebhookEvent < ActiveRecord::Migration[8.1]
  def change
    change_column_default :webhook_events, :status, "received"
  end
end
