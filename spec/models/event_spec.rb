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
require 'rails_helper'

RSpec.describe Event, type: :model do
  context "must have :title, :seat_capacity and :seat_availability atributes" do
    it "is valid with all correct attributes" do
      valid_event = Event.new(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100, seat_availability: 50)
      expect(valid_event).to be_valid
    end

    it "is invalid without title" do
      event_no_title = Event.new(seat_capacity: 100, seat_availability: 50)
      expect(event_no_title).not_to be_valid
    end
    it "is invalid without :seat_capacity " do
      event_no_seat_capacity = Event.new(title: "WestHam vs Arsenal - London Stadium", seat_availability: 50)

      expect(event_no_seat_capacity).not_to be_valid
    end
    it "is invalid without " do
      event_no_seat_availability = Event.new(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100)

      expect(event_no_seat_availability).not_to be_valid
    end
  end
end
