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
FactoryBot.define do
  factory :webhook_event do
    external_event_id { "1" }
    provider { "salesforce" }
    event_type { "customer.update" }
    payload { '{"":"", "":""}' }
  end
end
