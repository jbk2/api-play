# == Schema Information
#
# Table name: webhook_events
#
#  id                :bigint           not null, primary key
#  error_message     :string
#  event_type        :string
#  payload           :jsonb
#  provider          :string
#  status            :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  external_event_id :string
#
# Indexes
#
#  index_webhook_events_on_external_event_id  (external_event_id)
#
require 'rails_helper'

RSpec.describe WebhookEvent, type: :model do
  context "valid WebhookEvent params" do
    it "successfully creates a WebhookEvent record" do
      event = WebhookEvent.new(external_event_id: "1", provider: "salesforce",
        event_type: "customer.update", payload: '{"":"", "":""}')

      expect { event.save }.to change { WebhookEvent.count }.by(1)
    end
  end

  context "invalid WebhookEvent params" do
    it "returns a validation error without :event_type" do
      event = WebhookEvent.new(external_event_id: "1", provider: "salesforce",
        event_type: nil, payload: '{"":"", "":""}')

      expect { event.save }.to change { WebhookEvent.count }.by(0)
    end
  end
end
