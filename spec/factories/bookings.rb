# id             :bigint           not null, primary key
#  customer_email :string           not null
#  ticket_volume  :integer          not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  event_id       :integer          not null

FactoryBot.define do
  factory :two_ticket_booking, class: "Booking" do
    customer_email { "test@test.com" }
    ticket_volume { 2 }
    association :event
  end
end
