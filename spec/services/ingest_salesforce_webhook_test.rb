require "rails_helper"

RSpec.describe IngestSalesforceWebhook do
  describe ".call!" do
    it "marks the webhook event as completed" do
      webhook_event = create(:webhook_event, status: nil)

      described_class.call!(webhook_event.id)

      expect(webhook_event.reload.status).to eq("completed")
    end

    it "raises when webhook event id is not found" do
      expect {
        described_class.call!(999_999_999)
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
