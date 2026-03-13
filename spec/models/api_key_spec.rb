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
  pending "add some examples to (or delete) #{__FILE__}"
end
