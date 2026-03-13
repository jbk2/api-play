# == Schema Information
#
# Table name: api_keys
#
#  id         :bigint           not null, primary key
#  name       :string
#  revoked_at :string
#  scopes     :string           default([]), is an Array
#  token      :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_api_keys_on_token  (token) UNIQUE
#
require 'rails_helper'

RSpec.describe ApiKey, type: :model do
  context "validations" do
    it "is invalid without a name" do
      api_key = ApiKey.new(name: nil)

      expect(api_key).not_to be_valid
      expect(api_key.errors[:name]).to include("can't be blank")
    end

    it "is valid with a name (token is generated)" do
      api_key = ApiKey.new(name: "salesforce")

      expect(api_key.save).to eq(true)
      expect(api_key.reload.token).to be_present
    end
  end

  context "token generation (has_secure_token)" do
    it "does not change token when updating other attributes" do
      api_key = ApiKey.create!(name: "salesforce")
      original_token = api_key.token

      api_key.update!(name: "salesforce-rotated")

      expect(api_key.reload.token).to eq(original_token)
    end

    it "regenerates the token when regenerate_token is called" do
      api_key = ApiKey.create!(name: "salesforce")
      original_token = api_key.token

      api_key.regenerate_token

      expect(api_key.reload.token).to be_present
      expect(api_key.token).not_to eq(original_token)
    end

    it "enforces token uniqueness at the database level" do
      ApiKey.create!(token: "DUPLICATE_TOKEN", name: "one")

      expect {
        ApiKey.create!(token: "DUPLICATE_TOKEN", name: "two")
      }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end

  context "scopes column" do
    it "defaults scopes to an empty array" do
      api_key = ApiKey.create!(name: "no-scopes")

      expect(api_key.scopes).to eq([])
    end

    it "persists scopes as an array" do
      api_key = ApiKey.create!(name: "scoped", scopes: [ "webhooks:ingest" ])

      expect(api_key.reload.scopes).to eq([ "webhooks:ingest" ])
    end
  end
end
