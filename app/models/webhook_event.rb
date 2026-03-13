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
#  external_event_id :integer
#
# Indexes
#
#  index_webhook_events_on_external_event_id  (external_event_id)
#
class WebhookEvent < ApplicationRecord
  validates_presence_of :external_event_id, :event_type, :payload, :provider
  validates_uniqueness_of :external_event_id
end
