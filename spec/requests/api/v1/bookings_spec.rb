require 'rails_helper'

RSpec.describe "Api::V1::Bookings", type: :request do
  describe "POST /api/v1/bookings" do
    context "successful requests" do
      it "returns http created 201" do
        # event = create(:event)
        valid_booking = create(:two_ticket_booking)
        post "/api/v1/bookings", params: { booking: valid_booking }, as: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json.dig("data", "booking", "event_id")).to eq(valid_booking.event.id)
      end
      it "decrements the events seat availability according to booking seat volume" do
        # event = create(:event)
        valid_booking = create(:two_ticket_booking)

        expect {
          post "/api/v1/bookings", params: { booking: valid_booking }, as: :json
      }.to change { valid_booking.event.reload.seat_availability }
        .by(-valid_booking[:ticket_volume])
      end
    end

    context "seats cannot be oversold in case of two simultaneous booking requests" do
      it "doesn't double book seats" do
        event = create(:event, seat_availability: 2)

        payload = {
          event_id: event.id,
          customer_email: "a@test.com",
          ticket_volume: 2
        }

        responses = Queue.new

        threads = 2.times.map do |i|
          Thread.new do
            post "/api/v1/bookings",
              params: { booking: payload.merge(customer_email: "#{i}@test.com") },
              as: :json
            responses << response.status
          end
        end

        threads.each(&:join)
        statuses = 2.times.map { responses.pop }

        expect(statuses.count(201)).to eq(1)
        expect(statuses.count(409)).to eq(1)

        event.reload
        expect(event.seat_availability).to eq(0)
        expect(event.bookings.count).to eq(1)
      end
    end

    context "errors" do
      it "returns a 404 not found error where the event is missing" do
        booking_missing_event = build(:two_ticket_booking, event_id: 1000000)

        post "/api/v1/bookings", params: { booking: booking_missing_event }, as: :json

        expect(response).to have_http_status(:not_found)
        json = JSON.parse(response.body)
        expect(json.dig("error", "message")).to eq("Booking requests event does not exist")
      end

      it "returns http :conflict 409 where the event has no availability" do
        unavailable_event = create(:event, seat_availability: 0)
        booking = build(:two_ticket_booking, event_id: unavailable_event.id)

        post "/api/v1/bookings", params: { booking: booking }, as: :json

        expect(response).to have_http_status(:conflict)
        json = JSON.parse(response.body)
        expect(json.dig("error", "code")).to eq("INSUFFICIENT_SEATS")
        expect(json.dig("error", "message")).to eq("Not enough seats available")
      end
      it "returns a 422 unprocessable entity with invalid email" do
        event = create(:event)
        empty_email_booking = { event_id: event.id, customer_email: "", ticket_volume: 2 }

        post "/api/v1/bookings", params: { booking: empty_email_booking }, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        json = JSON.parse(response.body)
        expect(json.dig("error", "code")).to eq("VALIDATION_ERROR")
        expect(json.dig("error", "message")).to eq("Customer email can't be blank and Customer email must be a valid email")
      end
      it "returns a 422 unprocessable entity with missing :ticket_volume" do
        event = create(:event)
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
