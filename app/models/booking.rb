# == Schema Information
#
# Table name: bookings
# Database name: primary
#
#  id             :bigint           not null, primary key
#  customer_email :string           not null
#  ticket_volume  :integer          not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  event_id       :integer          not null
#
# Indexes
#
#  index_bookings_on_event_id  (event_id)
#
# Foreign Keys
#
#  fk_rails_...  (event_id => events.id)
#
class Booking < ApplicationRecord
  belongs_to :event
  validates_presence_of :ticket_volume, :customer_email
  validates_format_of :customer_email, with: URI::MailTo::EMAIL_REGEXP, message: "must be a valid email"
  validate :event_has_availability?

  private

  def event_has_availability?
    return unless event
    if event.seat_availability < ticket_volume.to_i
      errors.add(:ticket_volume, :insufficient_seats,
        message: "Not enough seat availability at event: #{event.title}")
    end
  end
end
