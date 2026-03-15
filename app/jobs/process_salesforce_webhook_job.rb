class ProcessSalesforceWebhookJob < ApplicationJob
  queue_as :default

  def perform(webhook_event_id)
    webhook_event = WebhookEvent.find(webhook_event_id)
    webhook_event.update!(status: "processing")

    IngestSalesforceWebhook.call!(webhook_event_id)

  rescue IngestSalesforceWebhook::TemporaryFailure => e
    webhook_event.update!(status: "failure")
    retry_job wait: 5.seconds
  end
end
