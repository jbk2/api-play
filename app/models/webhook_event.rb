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
class WebhookEvent < ApplicationRecord
  validates_presence_of :external_event_id, :event_type, :payload, :provider
  validates :external_event_id, uniqueness: { scope: :provider }
end
