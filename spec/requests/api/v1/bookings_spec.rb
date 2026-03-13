require 'rails_helper'

RSpec.describe "Api::V1::Bookings", type: :request do
  describe "POST /api/v1/bookings" do
    context "successful requests" do
      event = Event.create(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100, seat_availability: 100)
      valid_booking_request_json = { event_id: event.id, customer_email: "test@test.com", ticket_volume: 2 }
      # booking = Booking.new(event_id: event.id, customer_email: "test@test.com", ticket_volume: 1)
      # response_success_json = { message: "successful booking creation", booking_id: booking.id, event_id: booking.event.id, ticket_volume: booking.ticket_volume }
      it "returns http created 201" do
        post "/api/v1/bookings", params: { booking: valid_booking_request_json }, as: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json.dig("data", "booking", "event_id")).to eq(event.id)
      end
      it "decrements the events seat availability according to booking seat volume" do
        expect {
          post "/api/v1/bookings", params: { booking: valid_booking_request_json }, as: :json
      }.to change { event.reload.seat_availability }
        .by(-valid_booking_request_json[:ticket_volume])
      end
    end

    context "errors" do
      it "returns a 404 not found error where the event is missing" do
        event_missing_request_json = { event_id: 1000000, customer_email: "test@test.com", ticket_volume: 2 }

        post "/api/v1/bookings", params: { booking: event_missing_request_json }, as: :json

        expect(response).to have_http_status(:not_found)
        json = JSON.parse(response.body)
        expect(json.dig("error", "message")).to eq("Booking requests event does not exist")
      end

      it "returns http :conflict 409 where the event has no availability" do
        unavailable_event = Event.create(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100, seat_availability: 0)
        valid_request_json = { event_id: unavailable_event.id, customer_email: "test@test.com", ticket_volume: 2 }

        post "/api/v1/bookings", params: { booking: valid_request_json }, as: :json

        expect(response).to have_http_status(:conflict)
        json = JSON.parse(response.body)
        expect(json.dig("error", "code")).to eq("INSUFFICIENT_SEATS")
        expect(json.dig("error", "message")).to eq("Not enough seats available")
      end
      it "returns a 422 unprocessable entity with invalid email" do
        event = Event.create(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100, seat_availability: 100)
        email_empty_request_json = { event_id: event.id, customer_email: "", ticket_volume: 2 }

        post "/api/v1/bookings", params: { booking: email_empty_request_json }, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        json = JSON.parse(response.body)
        expect(json.dig("error", "code")).to eq("VALIDATION_ERROR")
        expect(json.dig("error", "message")).to eq("Customer email can't be blank and Customer email must be a valid email")
      end
      it "returns a 422 unprocessable entity with missing :ticket_volume" do
        event = Event.create(title: "WestHam vs Arsenal - London Stadium", seat_capacity: 100, seat_availability: 100)
        no_ticket_vol_request_json = { event_id: event.id, customer_email: "test@test.com" }

        post "/api/v1/bookings", params: { booking: no_ticket_vol_request_json }, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        json = JSON.parse(response.body)
        expect(json.dig("error", "code")).to eq("VALIDATION_ERROR")
        expect(json.dig("error", "message")).to eq("Ticket volume can't be blank")
      end
    end
  end
end
