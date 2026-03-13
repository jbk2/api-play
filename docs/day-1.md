# Day 1 — Rails API fundamentals (build + explain)

## Outcome
Be comfortable implementing a small Rails JSON endpoint end-to-end while narrating your thinking (route → controller → model/validation → errors → tests).

## Warm-up (15 min)
- Read `config/routes.rb`, an example controller, and one model.
- Say out loud what each layer is responsible for (routing vs controller vs model vs DB).

## Exercise 1 (60–90 min): `POST /api/v1/bookings`
Implement a “create booking” endpoint like you might build with an integrations team: clean contract, correct status codes, clear errors.

### Contract (write this first)
- **Request JSON**

```json
{ "booking": { "event_id": 1, "customer_email": "a@b.com", "ticket_volume": 2 } }
```

- **Responses**
  - **201 Created**: `{ "data": { ...booking... } }`
  - **422 Unprocessable Entity** (invalid input): `{ "error": { "code": "validation_error", "message": "..." } }`
  - **404 Not Found** (event missing): `{ "error": { "code": "not_found", "message": "Event not found" } }`
  - **409 Conflict** (capacity conflict / sold out): `{ "error": { "code": "sold_out", "message": "Not enough tickets remaining" } }`

### Rules
- Event must exist.
- `ticket_volume` must be a positive integer.
- Must not exceed remaining capacity.

### Mid-level “narration” lines (practice saying these)
- “I’ll start with the happy path, then add error handling and edge cases.”
- “I’m separating validation (422) from state conflict (409).”
- “I’ll add a transaction and then a lock to avoid overselling.”

## Exercise 2 (45–60 min): prevent overselling (concurrency)
Harden booking creation:
- wrap in a DB transaction
- lock the event row during capacity check + insert (e.g. `event.with_lock`)

### What to be able to explain
- What a race condition is (two requests read remaining seats at the same time).
- Why row locking fixes it.
- Why 409 is the right code for “capacity conflict”.

## Exercise 3 (45–60 min): request specs (high signal)
Write 3 request specs:
- **creates booking** → expects 201 and returns booking data
- **sold out** → expects 409
- **invalid email / ticket_volume** → expects 422

While pairing, this is the pattern interviewers want to see:
- write a failing spec
- implement smallest change
- re-run tests

## Exercise 4 (20–30 min): API hygiene
- Use a consistent error shape everywhere.
- Avoid leaking internal exception messages to API consumers.
- Replace ad-hoc `puts` with parsing `response.body` / `response.parsed_body`.

## Quick self-check (5 min)
Can you explain, without looking:
- why 201 vs 200 for creates
- why 422 vs 409
- how you’d make the endpoint safe under concurrency

