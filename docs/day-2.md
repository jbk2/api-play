# Day 2 — Integrations realism (webhooks, idempotency, auth) in *this* app

## Outcome
Be able to implement and reason about a production-style inbound integration: webhook → verify → persist → async job → idempotent processing → observability.

## Today’s constraint (deliberate)
Build everything inside this repo, following the same pattern you used on Day 1:
- controller is thin
- service object does the work and raises domain errors
- controller translates errors into HTTP status + consistent JSON
- request specs prove behavior

## Warm-up (15 min)
- Sketch the flow on paper:
  - Provider → Rails endpoint → verification → store event → enqueue job → process → update domain models

## Exercise 1 (60–90 min): webhook receiver
Add a new endpoint in this app: `POST /api/v1/webhooks/salesforce`

Suggested structure (mirrors your `CreateBooking` approach):
- `app/controllers/api/v1/webhooks/salesforce_controller.rb`
- `app/services/ingest_salesforce_webhook.rb`
- `app/jobs/process_salesforce_webhook_job.rb` (or similar)

### Contract
- **Request JSON**

```json
{ "event_id": "abc123", "type": "contact.updated", "data": { } }
```

- **Response**
  - Return **200 OK quickly** with `{ "ok": true }` (or **202 Accepted** if you want to indicate async processing).

### Requirements
- Verify authenticity (choose one for the exercise):
  - shared secret header, or
  - HMAC signature header
- Persist raw event payload before processing.
- Enqueue a background job to process it.

### Data model (create a table for this)
Create a `WebhookEvent` (or `InboundWebhookEvent`) model with at least:
- `provider` (e.g. `"salesforce"`)
- `external_event_id` (e.g. `"abc123"`)
- `event_type` (e.g. `"contact.updated"`)
- `payload` (JSON / jsonb)
- `received_at`, `processed_at`
- optional: `status` + `error_message`

### “Say out loud” lines
- “We respond quickly to avoid provider timeouts.”
- “We store the raw payload for replay/debugging.”
- “Processing is async so retries don’t block the webhook request.”

## Exercise 2 (45–60 min): idempotency (dedupe)
Add an idempotency guarantee:
- Store `provider` + `external_event_id`.
- Enforce uniqueness at the DB level (unique index).
- If the same event arrives twice:
  - return 200/202, and
  - do not re-process.

### What to be able to explain
- Why dedupe belongs in the DB (not just Ruby code).
- How this prevents double-updates when providers retry.

## Exercise 3 (45–60 min): failure + retry strategy (design + small code)
Design the retry story (you can implement a small piece):
- retry count + exponential backoff
- “dead letter” concept (after N retries)
- alerting/monitoring hooks

Practice explaining:
- transient vs permanent failures
- where you’d log
- what metric you’d track (e.g. processed events, failures, lag)

## Exercise 4 (30–45 min): tests for the webhook
Write request specs:
- valid webhook → returns quickly, creates webhook event row
- duplicate webhook → still returns ok, does not create duplicate row
- invalid signature → 401/403

Tip: use the same request spec style as `spec/requests/api/v1/bookings_spec.rb`:
- `post "...", params: { ... }, as: :json`
- parse `JSON.parse(response.body)`

## Mini-module (60–90 min): API authentication + authorisation (junior → junior-mid)
This is **highly relevant** for an integrations team: you’ll often protect endpoints for partners, internal services, and webhook senders.

### Concepts to be able to explain (without going deep)
- **AuthN vs AuthZ**
  - **Authentication (AuthN)**: who are you?
  - **Authorisation (AuthZ)**: what are you allowed to do?
- **Human auth vs machine-to-machine (M2M)**
  - **Human**: session cookies *or* JWT access tokens
  - **M2M**: API keys or OAuth2 client credentials (common for integrations)
  - **Webhooks**: verify the sender (HMAC/shared secret), not “log in a user”
- **JWT (light touch)**
  - what it is: signed token with claims (e.g. `sub`, `exp`)
  - why it’s used: stateless auth between services
  - what you must still do: expiry, key rotation, revoke strategy (at least conceptually)
- **Least privilege**
  - prefer **scopes/permissions** over one “god key”
  - examples: `bookings:write`, `webhooks:ingest`
  - rotate/revoke keys; log usage; avoid leaking tokens in logs
- **401 vs 403**
  - **401 Unauthorized**: missing/invalid credentials
  - **403 Forbidden**: credentials valid, but not allowed (missing scope/role)

### Practical exercise (build this in `api_play`)
Add a simple **API key + scopes** system to protect one endpoint (e.g. your Salesforce webhook ingest).

Suggested approach:
- Create an `ApiKey` model/table:
  - `token` (store securely; in real life you’d hash it)
  - `name`
  - `scopes` (string array or text)
  - `revoked_at`
- Require a header:
  - `Authorization: Bearer <token>`
- Implement:
  - **401** when missing/invalid/revoked
  - **403** when valid token but missing scope
- Write request specs:
  - missing token → 401
  - wrong token → 401
  - correct token, wrong scope → 403
  - correct token + scope → 200/202

## Quick self-check (5 min)
Can you clearly state:
- idempotency key choice
- auth choice and why
- what happens when processing fails

