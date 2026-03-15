require 'rails_helper'

RSpec.describe "Events", type: :request do
  describe "GET /index" do
    url = "/api/v1/events"
    it "returns http success" do
      api_key = create(:api_key, scopes: [ "events:read" ])
      headers = { "Authorization" => "Bearer #{api_key.token}" }
      get url, headers: headers, as: :json

      expect(response).to have_http_status(:success)
    end
  end
end
