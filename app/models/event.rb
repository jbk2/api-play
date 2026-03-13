class Event < ApplicationRecord
  validates_presence_of :title, :seat_capacity, :seat_availability

  has_many :bookings
end
