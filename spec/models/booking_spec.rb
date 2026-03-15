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
require 'rails_helper'

RSpec.describe Booking, type: :model do
  context "with valid attributes" do
    event = Event.create(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100, seat_availability: 50)
    valid_booking = Booking.new(event_id: event.id, customer_email: "test@test.com", ticket_volume: 1)
    it "the event on the booking must exist" do
      bookings_event = valid_booking.event
      expect(bookings_event).to be_present
    end
    it "has the correct attributes" do
      expect(valid_booking).to have_attributes(
        event_id: event.id,
        customer_email: "test@test.com",
        ticket_volume: 1
      )
    end
  end

  context "with invalid attributes" do
    it "will not save without event_id" do
      booking_no_event_id = Booking.new(customer_email: "test@test.com", ticket_volume: 1)

      expect { booking_no_event_id.save!(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
      expect(booking_no_event_id).not_to be_valid
    end

    it "will not save without valid email" do
      booking_no_email_attr = Booking.new(event_id: 1, ticket_volume: 1)
      booking_empty_email = Booking.new(event_id: 1, customer_email: "", ticket_volume: 1)

      expect { booking_no_email_attr.save!(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
      expect(booking_empty_email).not_to be_valid
      expect(booking_empty_email.errors[:customer_email]).to include("must be a valid email", "can't be blank")
    end
    it "will not save without tickets_volume" do
      booking_empty_ticket_volume = Booking.new(event_id: 1, customer_email: "test@test.com")

      expect { booking_empty_ticket_volume.save!(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
      expect(booking_empty_ticket_volume).not_to be_valid
      expect(booking_empty_ticket_volume.errors[:ticket_volume]).to include("can't be blank")
    end
  end
end
