#  id                :bigint           not null, primary key
#  seat_availability :integer          not null
#  seat_capacity     :integer          not null
#  title             :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null

FactoryBot.define do
  factory :event do
    seat_availability { 100 }
    seat_capacity { 100 }
    title { "Westham vs Arsenal" }
  end
end
