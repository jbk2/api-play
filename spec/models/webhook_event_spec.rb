require 'rails_helper'

RSpec.describe WebhookEvent, type: :model do
  context "valid WebhookEvent params" do
    it "successfully creates a WebhookEvent record" do
      event = WebhookEvent.new(external_event_id: 1, provider: "salesforce",
        event_type: "customer.update", payload: '{"":"", "":""}')

      expect { event.save }.to change { WebhookEvent.count }.by(1)
    end
  end

  context "invalid WebhookEvent params" do
    it "returns a validation error without :event_type" do
      event = WebhookEvent.new(external_event_id: 1, provider: "salesforce",
        event_type: nil, payload: '{"":"", "":""}')

      expect { event.save }.to change { WebhookEvent.count }.by(0)
    end
  end
end
