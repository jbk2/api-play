# Day 3 — Pairing skills in *this* app: debug, refactor, performance, data safety

## Outcome
Get fast at reading unfamiliar Rails code, reproducing issues, fixing them safely, and communicating tradeoffs. This is the “build/fix together” day.

## Today’s constraint (deliberate)
Work inside this repo and treat it like an interview codebase:
- make a change
- make/adjust a spec
- rerun specs
- refactor only after green

## Warm-up (15 min): your debugging loop
Practice saying and doing this loop:
- “What’s the expected behavior?”
- “How do we reproduce it?”
- “What changed?”
- “What’s the smallest fix?”
- “How do we prove it’s fixed (test)?”

## Exercise 1 (60–90 min): race condition bug (overselling)
Use your current Day 1 code as the baseline and practice *breaking then fixing* it:
- temporarily remove the `Event.transaction` + row lock in `CreateBooking`
- prove overselling is possible (even if you simulate it with two threads in a spec)
- reintroduce locking and confirm the test goes green

### Fix goals
- Use a transaction and row lock (`with_lock`) around:
  - compute remaining
  - create booking
- Add a request spec (or model spec) that proves the behavior you want.

### “Say out loud” lines
- “This is a classic time-of-check vs time-of-use issue.”
- “Locking the event row makes the check + insert atomic.”

## Exercise 2 (45–60 min): refactor for readability (service boundaries)
Refactor a real piece of your app (good candidates: the webhook ingest service you’ll add on Day 2, or `CreateBooking`):
- reduce branching
- extract private methods (`find_event`, `render_error`, etc.)
- return early (“guard clauses”)
- unify response format

Explain:
- why smaller methods make pairing safer
- how a consistent API contract helps integrators

## Exercise 3 (45–60 min): fix a failing test
Create (or find) a failing test and fix it without “papering over”:
- wrong status code
- incorrect validation
- missing required param
- `RecordNotFound` bubbling up

Practice:
- read failure output
- locate the responsible layer (spec/controller/model)
- make the minimal code change
- rerun tests

## Exercise 4 (45–60 min): performance smell (N+1)
Add a new endpoint to this app: `GET /api/v1/events`

Return each event with a derived value like `bookings_count` (or `tickets_sold`).

Then practice:
- spotting an N+1 (conceptually)
- fixing via eager loading (`includes`) or an aggregate query (`left_joins + group`)
- explaining the tradeoff (query complexity vs simplicity)

## Quick self-check (5 min)
Can you confidently explain:
- where to handle `ActiveRecord::RecordNotFound` (controller boundary)
- when to use 404 vs 422 vs 409
- how you would add logging/metrics for an integration endpoint

