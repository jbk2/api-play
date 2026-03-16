FactoryBot.define do
  factory :api_key do
    name { "salesforce" }
    scopes { [ "webhooks:ingest" ] }
  end
end
