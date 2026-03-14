require 'rails_helper'

RSpec.describe ProcessSalesforceWebhookJob, type: :job do
  it "processes the salesforce webhook" do
    webhook_event = create(:webhook_event)

    expect(IngestSalesforceWebhook).to receive(:call!).with(webhook_event.id)

    perform_enqueued_jobs do
      ProcessSalesforceWebhookJob.perform_later(webhook_event.id)
    end
  end
end
