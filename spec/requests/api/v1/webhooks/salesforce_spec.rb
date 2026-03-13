require 'rails_helper'

RSpec.describe "Api::V1::Webhooks::Salesforce", type: :request do
  describe "POST /api/v1/webhooks/salesforce" do
    url = "/api/v1/webhooks/salesforce"
    payload = { webhook: { "event_id": 1, "type": "contact.updated", "data": {} } }

    context "with valid auth token, json, and unique event_id" do
      api_key = ApiKey.create(name: "salesforce", scopes: [ "webhooks:ingest" ])
      headers = { "Authorization" => "Bearer #{api_key.token}" }

      it "returns http :accepted / 202 " do
        post url, headers: headers, params: payload, as: :json

        expect(response).to have_http_status(202)
      end

      it "is idempotent: duplicate event_id doesn't create 2nd row" do
        expect {
          post url, headers: headers, params: payload, as: :json
          post url, headers: headers, params: payload, as: :json
        }.to change { WebhookEvent.count }.by(1)

        expect(response).to have_http_status(202)
      end
    end

    context "with valid json, unique event_id, but no auth token" do
      it "returns http :unauthorized / 401 " do
        post url, params: payload, as: :json

        expect(response).to have_http_status(401)
      end
    end
  end
end
