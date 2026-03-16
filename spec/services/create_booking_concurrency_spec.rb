# frozen_string_literal: true

require "rails_helper"

RSpec.describe CreateBooking do
  # Small helper to encourage two threads to reach the same point.
  # If only one arrives (e.g. because the other is blocked by a row lock),
  # the wait times out so the spec doesn't hang.
  class Barrier
    def initialize(target:, timeout_seconds:)
      @target = target
      @timeout_seconds = timeout_seconds
      @count = 0
      @mutex = Mutex.new
      @cv = ConditionVariable.new
    end

    def await
      @mutex.synchronize do
        @count += 1

        if @count >= @target
          @cv.broadcast
          return
        end

        @cv.wait(@mutex, @timeout_seconds)
      end
    end
  end

  it "prevents overselling seats under concurrency" do
    event = create(:event, seat_capacity: 2, seat_availability: 2)

    barrier = Barrier.new(target: 2, timeout_seconds: 0.2)

    # Force both threads to pass the availability check before either creates a booking.
    # Without `Event.lock`/a transaction, both can create a booking and oversell.
    allow(Booking).to receive(:create!).and_wrap_original do |orig, *args, **kwargs|
      barrier.await
      orig.call(*args, **kwargs)
    end

    errors = Queue.new

    threads = 2.times.map do |i|
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          CreateBooking.call!(
            event_id: event.id,
            customer_email: "#{i}@test.com",
            ticket_volume: 2
          )
        rescue StandardError => e
          errors << e
        end
      end
    end

    threads.each(&:join)

    event.reload

    expect(Booking.where(event_id: event.id).count).to eq(1)
    expect(event.seat_availability).to eq(0)

    # Optional: confirm the failure is the expected domain error.
    expect(errors.pop).to be_a(CreateBooking::InsufficientSeats)
  end
end
