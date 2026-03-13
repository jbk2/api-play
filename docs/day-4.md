# Day 4 — Full mock interview simulation (integrations-focused) in *this* app

## Outcome
Run a realistic “pairing” session: clarify requirements, implement a thin slice, handle edge cases, add tests, and communicate tradeoffs.

## Today’s constraint (deliberate)
Do it all inside this Rails API app, like you’re on the interview laptop:
- start from an existing codebase (this one)
- implement a thin vertical slice
- write/adjust request specs
- keep your changes small and well-structured

## Mock prompt A (pick one) (10 min)
### A1: “Sync bookings into Salesforce”
When a booking is created/updated/cancelled in Easol, sync a record to Salesforce.

### A2: “Salesforce pushes contact updates to Easol”
Ingest an inbound event and update local customer/contact data.

## Phase 1 — Clarify requirements (10–15 min)
Ask and write down answers:
- Direction: one-way or two-way?
- Freshness: real-time vs near-real-time?
- Objects: what maps to what (Contact/Account/Custom Object)?
- Scale: approximate volume and burstiness?
- Failure tolerance: retry window, acceptable lag?
- Security: OAuth? API key? shared secret for webhooks?
- Rate limits: what happens when you hit them?

## Phase 2 — Design (whiteboard in 5 boxes) (15–20 min)
Draw boxes:
- Rails controller (inbound/outbound trigger)
- Persistence (mapping table + webhook/event log)
- Background jobs (process + retry)
- External API client (Salesforce adapter)
- Observability (logs/metrics)

Say out loud:
- “I’m going to start with a minimal vertical slice and then harden it.”

## Phase 3 — Implement a thin slice (45–75 min)
Choose one small piece to implement end-to-end:
- `POST /api/v1/integrations/salesforce/sync` → enqueue job → return job id
OR
- `POST /api/v1/webhooks/salesforce` → verify → persist event → enqueue job → return quickly

Minimum bar:
- one controller action
- one model/table for tracking integration state or webhook events (reuse your Day 2 `WebhookEvent`)
- one job stub
- request specs for success + one failure

Suggested “Salesforce outbound sync” minimal slice (no real Salesforce needed):
- Create `SalesforceSyncRun` (or `IntegrationSyncRun`) model with:
  - `provider` (`"salesforce"`)
  - `status` (`queued/running/succeeded/failed`)
  - `started_at`, `finished_at`
  - `error_message`
- Controller: creates a sync run row, enqueues a job with that id, returns 202 + sync_run_id
- Job: loads recent bookings and “pretends” to send them via a stub client

## Phase 4 — Add “production hardening” talking points (10–15 min)
Even if you don’t fully code these, discuss them clearly:
- idempotency key choice and DB uniqueness
- retry strategy + backoff + dead-letter concept
- token refresh / secrets storage
- auth model choice (human vs M2M vs webhooks)
- least privilege (scoped API keys/permissions; avoid “god tokens”)
- 401 vs 403 semantics (invalid credentials vs insufficient permissions)
- safe logging (no PII / tokens)
- rate limit handling (throttle, queueing, backoff)

## Phase 5 — Pairing communication drill (10 min)
Practice these phrases (use them naturally):
- “Before I code, I want to confirm the request/response contract.”
- “I’ll write a small test first so we know when we’re done.”
- “We can do it the simple way now, and I’ll call out how to harden it for production.”
- “What tradeoff do you prefer here: simplicity or flexibility?”

## Quick self-check (5 min)
You’re ready if you can:
- implement a small endpoint quickly
- explain 201/202/422/404/409 choices
- explain idempotency and retries without prompting
- stay calm and collaborative while debugging

