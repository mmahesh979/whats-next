# What's Next

A family task, list and notes app. Native Android first. Read these before any work:

- `docs/decisions.md`: the settled stack and how the project runs. Don't relitigate; propose a change to the owner if one is truly needed.
- `docs/plan.md`: the phases. Work only on the current phase unless asked.
- `docs/handoff-v0.1.0.md`: the product spec.
- `design/Whats Next App v2.dc.html`: the clickable prototype, the design source of truth. `design/tokens.css` holds the tokens. If the spec and prototype disagree, the prototype wins; flag the mismatch.
- `docs/product-questions.md`: open product questions. Ask the owner the ones for the current phase before building that part.

## The owner

Busy, with little time. Wants the project built almost entirely by Claude, at a high standard. So:
- Don't ask what you can decide from these docs or a sensible default. Do ask product questions, and anything hard to undo.
- Keep messages short. Lead with what changed and what you need from them.
- Their touchpoints: product decisions, approving PRs, testing builds on their phone.

## Layout

- `app/`: Android app (Kotlin, Jetpack Compose).
- `shared/`: the app's pure-Kotlin business rules (scheduling, repeats, sharing helpers for the UI), no Android or `java.*` APIs. Rules live here once, never duplicated in the app.
- `server/`: Django + DRF backend (gunicorn), runs as a systemd service on this machine. It owns access and permissions (its tests are the source of truth) and validates data; it doesn't re-implement the scheduling rules.
- The API contract is the OpenAPI schema the server generates; the app's client is generated from it.

## Definition of done

A change is done only when:
1. It builds, and lint and all tests pass.
2. Business rules in `shared/` have unit tests, including edge cases (period boundaries, time zones, repeats).
3. Server endpoints have tests against a real Postgres (the `whats_test` database, never `whats_next`), including permission checks (someone outside a circle can't see or change its data).
4. UI changes are checked against the prototype with screenshots.
5. Docs are updated if a decision or behaviour changed.

## Never

- Change the database schema without a tracked migration and a fresh backup.
- Deploy without the deploy script (it backs up first).
- Commit secrets (FCM keys, signing keys, DB passwords). They live outside the repo.
- Skip or weaken a failing test to get green.
- Touch anything on this server outside this project and its service.

## Workflow

- Work on a branch, open a PR, get an independent review (a reviewer agent that didn't write the code), then the owner approves.
- Small PRs, one concern each.
