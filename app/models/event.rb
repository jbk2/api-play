# == Schema Information
#
# Table name: events
# Database name: primary
#
#  id                :bigint           not null, primary key
#  seat_availability :integer          not null
#  seat_capacity     :integer          not null
#  title             :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#
class Event < ApplicationRecord
  has_many :bookings

  validates_presence_of :title, :seat_capacity, :seat_availability

  scope :last_100_with_bookings, -> {
    includes(:bookings).order(created_at: :desc).limit(100)
  }
end
