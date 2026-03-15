# Day 3+4 — One-day consolidation (outbound Salesforce + interview drill)

## Goal (what “good” looks like)
By end of the day you can confidently build + explain:
- **Outbound integration**: trigger a sync → async job → update local tracking → handle retries/backoff.
- **Data safety**: demonstrate a race condition and fix it with **transaction + row lock**.
- **API discipline**: thin controllers, consistent JSON responses, request specs, correct HTTP statuses.
- **Integrations talk-track**: idempotency, retries, rate limits, auth, observability.

## Constraints (time reality)
You’re running ~2–3× the original estimates. So we focus on **one strong vertical slice** + **one strong debugging/data-safety story**. Performance is optional.

---

## Block A (60–90 min) — Concurrency / data safety (booking oversell)
**Goal**: have a proof you can explain in interview.

- Create (or keep) a spec that demonstrates overselling if you remove locking.
- Fix by ensuring the “check seats + create booking + decrement seats” is atomic:
  - transaction + row lock (`Event.lock` or `event.with_lock`)

**Say out loud**
- “This is time-of-check vs time-of-use.”
- “Row lock makes check+write atomic; otherwise two requests can both pass validation.”

---

## Block B (2–3 hours) — Outbound Salesforce sync vertical slice (the mock interview build)
### Prompt
“When a booking is created (or on-demand), sync it to Salesforce.”

### Scope (minimal but interview-real)
Build an endpoint that queues a sync run and returns quickly:

- `POST /api/v1/integrations/salesforce/sync_bookings`
  - returns **202 Accepted**
  - returns a `sync_run_id` so you can trace it

### Data model
Create a `SalesforceSyncRun` (or generic `IntegrationSyncRun`) model with:
- `provider` (e.g. `"salesforce"`)
- `status` (`queued`, `running`, `succeeded`, `failed`)
- `started_at`, `finished_at`
- `error_message`

Optional (bonus, very interview-friendly):
- a `SalesforceBookingMapping` table: `booking_id`, `salesforce_record_id` (lets you talk about idempotent upserts)

### Code shape (keep it consistent with your repo)
- Controller: creates sync run row, enqueues job, renders 202 JSON.
- Job: marks run `running`, loads bookings, calls a client, marks run `succeeded` or `failed`.
- Client: a stub adapter (no real network needed) that can raise:
  - transient failure (retry)
  - permanent failure (mark failed, no retry)

### Tests (minimum)
- Request spec: POST returns 202 and creates a sync run row.
- Job/service spec: status transitions happen (`queued → running → succeeded`), and transient failures retry.

**Say out loud**
- “Controller is thin; job owns the long-running work.”
- “We’d handle rate limits with backoff + queueing.”
- “We’d make outbound writes idempotent by upserting using a stable external id.”

---

## Block C (45–60 min) — Hardening checklist (talk-tracks + small code)
You don’t have to code all of this, but you should be able to explain it clearly:

- **Idempotency**:
  - inbound: DB unique index (you already did this)
  - outbound: upsert with a stable external key; mapping table
- **Retries**:
  - transient vs permanent failure
  - exponential backoff
  - dead-letter after N retries
- **Security**:
  - M2M outbound uses OAuth client credentials (conceptually)
  - webhooks use signature/HMAC or API key (you implemented API key)
  - 401 vs 403
- **Observability**:
  - correlation id / sync_run_id in logs
  - metrics: runs queued/succeeded/failed + lag
  - avoid logging PII/tokens

---

## Block D (optional, if time) — Performance smell: N+1
Add `GET /api/v1/events` returning derived `bookings_count`.

Practice explaining:
- why N+1 happens
- fix options: `includes` vs `left_joins + group`
- tradeoffs (simplicity vs query complexity)

---

## Quick 10-minute interview drill (memorise)
### Status codes
- **201** created (sync completed right now)
- **202** accepted (queued/async)
- **404** not found (missing resource)
- **409** conflict (state conflict: sold out)
- **422** validation error (bad input)

### One-liners
- “Idempotency belongs in the database.”
- “Webhooks: respond quickly after verify+persist; processing is async with retries.”
- “Lock the row to make check+write atomic.”

