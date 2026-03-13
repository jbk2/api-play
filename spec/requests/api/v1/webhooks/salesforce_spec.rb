require 'rails_helper'

RSpec.describe "Api::V1::Webhooks::Salesforces", type: :request do
  describe "GET /create" do
    it "returns http success" do
      get "/api/v1/webhooks/salesforce/create"
      expect(response).to have_http_status(:success)
    end
  end

end
