class Api::V1::EventsController < ApplicationController
  before_action -> { authenticate_api_key!(required_scope: "events:read") }

  def index
    # we got through auth already
    # now get all events and their bookings count with no n+1
    # return it in good data strcture
    events = Event.last_100_with_bookings
    payload = events.map do |e|
      {
        id: e.id,
        title: e.title,
        seat_capacity: e.seat_capacity,
        seat_availability: e.seat_availability,
        bookings_count: e.bookings.count,
        bookings_emails: e.bookings.map(&:customer_email)
      }
    end

    render json: payload, status: 201
  end
end
