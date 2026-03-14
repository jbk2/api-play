FactoryBot.define do
  factory :webhook_event do
    external_event_id { "1" }
    provider { "salesforce" }
    event_type { "customer.update" }
    payload { '{"":"", "":""}' }
  end
end
