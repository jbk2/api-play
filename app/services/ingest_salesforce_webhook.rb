class IngestSalesforceWebhook
  class TemporaryFailure < StandardError; end

  def self.call!(webhook_event_id)
    webhook_event = WebhookEvent.find(webhook_event_id)
    will_fail = rand(4) == 0

    raise TemporaryFailure, "attempted & failed" if will_fail
    webhook_event.update!(status: "completed")
  end
end
