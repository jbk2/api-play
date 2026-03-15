# == Schema Information
#
# Table name: api_keys
# Database name: primary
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
class ApiKey < ApplicationRecord
  has_secure_token

  validates_presence_of :name, :token, :scopes
end
