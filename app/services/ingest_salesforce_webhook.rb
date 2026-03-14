class IngestSalesforceWebhook
  def self.call!(webhook_event_id)
    webhook_event = WebhookEvent.find(webhook_event_id)
    webhook_event.update!(status: "completed")
  end
end
