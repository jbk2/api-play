class ProcessSalesforceWebhookJob < ApplicationJob
  queue_as :default

  def perform(webhook_event_id)
    IngestSalesforceWebhook.call!(webhook_event_id)
  end
end
