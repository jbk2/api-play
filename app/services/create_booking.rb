class CreateBooking
  class EventNotFound < StandardError; end
  class InsufficientSeats < StandardError; end

  def self.call!(event_id:, customer_email:, ticket_volume:)
    Event.transaction do
      event = Event.lock.find_by(id: event_id)
      raise EventNotFound unless event

      raise InsufficientSeats if ticket_volume.to_i > event.seat_availability

      booking = Booking.create!(
        event: event,
        customer_email: customer_email,
        ticket_volume: ticket_volume
      )

      event.update!(seat_availability: event.seat_availability - ticket_volume)

      booking
    end
  end
end
