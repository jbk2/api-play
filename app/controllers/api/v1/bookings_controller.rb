class Api::V1::BookingsController < ApplicationController
  def create
    booking = CreateBooking.call!(
      event_id: booking_params[:event_id],
      customer_email: booking_params[:customer_email],
      ticket_volume: booking_params[:ticket_volume]
    )

    render json: { data: { booking: booking },
      message: "Successfully created booking, booking id##{booking.id}"
    }, status: :created

    rescue CreateBooking::EventNotFound
      render json: { error: { code: "EVENT_NOT_FOUND",
          message: "Booking requests event does not exist" }
        }, status: :not_found

    rescue CreateBooking::InsufficientSeats
      render json: { error: { code: "INSUFFICIENT_SEATS",
        message: "Not enough seats available" }
      }, status: :conflict

    rescue ActiveRecord::RecordInvalid => e
      render json: { error: { code: "VALIDATION_ERROR",
      message: e.record.errors.full_messages.to_sentence }
      }, status: :unprocessable_entity
  end

  private
  def booking_params
    params.require(:booking).permit(:event_id, :customer_email, :ticket_volume)
  end
end
