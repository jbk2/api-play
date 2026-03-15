# == Schema Information
#
# Table name: webhook_events
# Database name: primary
#
#  id                :bigint           not null, primary key
#  error_message     :string
#  event_type        :string
#  payload           :jsonb
#  provider          :string
#  status            :string           default("received")
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  external_event_id :string
#
# Indexes
#
#  index_webhook_events_on_external_event_id               (external_event_id)
#  index_webhook_events_on_provider_and_external_event_id  (provider,external_event_id) UNIQUE
#
require 'rails_helper'

RSpec.describe WebhookEvent, type: :model do
  context "valid WebhookEvent params" do
    it "successfully creates a WebhookEvent record" do
      event = build(:webhook_event)

      expect(event).to be_valid
      expect { event.save }.to change { WebhookEvent.count }.by(1)
    end
  end

  context "status defaults to 'received'" do
    it "automatically fills default column with 'received" do
      event = create(:webhook_event)

      expect(event.status).to eq("received")
    end
  end

  context "invalid WebhookEvent params" do
    it "returns a validation error without :event_type" do
      event = build(:webhook_event, event_type: nil)

      expect(event).not_to be_valid
      expect { event.save }.to change { WebhookEvent.count }.by(0)
    end
  end

  context "provider and external_event_id uniqueness" do
    it "is invalid with a non unique combination" do
      event = create(:webhook_event)
      event2 = build(:webhook_event)

      expect(event2).not_to be_valid
    end

    it "is valid with different provider but same external_event_id" do
      event = create(:webhook_event)
      event2 = create(:webhook_event, provider: "stripe")
      expect(event2).to be_valid
    end
  end
end
