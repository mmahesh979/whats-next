# Decisions

Settled on 2026-11-28 with the owner. Change a decision only by editing this file, with the date and the reason.

## Stack

| Area | Decision | Why |
|---|---|---|
| App | Native Android: Kotlin + Jetpack Compose | Android is the primary target. Elegant custom UI, home-screen widgets and deep phone integration (reminders, notifications) matter most. iOS is "if and when", via Kotlin Multiplatform. |
| Backend | Own server: **Django + Django REST Framework** + Postgres. A standalone Django project with its own database and service, separate from the owner's other Django web app. *Changed 2026-11-28: was Kotlin (Ktor).* | With offline-first and on-phone reminders the server is thin (sign-in, sync, permissions, FCM), so sharing Kotlin rules with it gains little. Django brings the admin UI (users, circles, passcode resets), auth and throttling libraries and generated migrations, and matches the owner's other web app: one server stack. Scales comfortably past 10k users; at that size hosting and accounts are the limits, not the framework. Still a custom backend rather than Supabase, as before. |
| Hosting | Owner's bare-metal Ubuntu home server. Django (gunicorn) runs as a **systemd service**, Postgres installed with apt. **No Docker.** | Simple, light, owner preference. |
| Environments | **One** server, one live database, one app config. No separate dev/prod (tests use their own database, see Databases). | Side project. Add a dev instance later if the family relies on it. |
| Public access | **Tailscale Funnel** hostname (`*.ts.net`) for the API (all phones). Funnel exposes **only the API paths**; `/admin` is reachable only over the tailnet, and a deploy check confirms it isn't public. *Changed 2026-11-28: was Cloudflare Tunnel.* | No open router ports, no domain needed, Tailscale is already on the server. Traffic is small JSON, far below Funnel's bandwidth limits. Move to Cloudflare Tunnel if we buy a domain or start serving large files. |
| Sign-in | Email + a **fixed passcode** per user (not an OTP), set by the admin in Django admin and stored hashed; only the admin can reset it. Rate limited per email and per IP, with exponential backoff on failures. Success returns a long-lived session token. *Decided 2026-11-28.* | Email-only is unsafe on a public URL. This is the interim; a proper login module comes later. |
| Data on the phone | **Offline-first.** The phone's local database (Room) is what the screens read; every write goes to the local DB plus an outbox, and a sync worker pushes and pulls. *Changed 2026-11-28: was online-only, offline sync in v2.* | A home server has outages; online-only would lose edits. Retrofitting later means rewriting every screen. Undo becomes "hold the write in the outbox for 5 s". |
| Reminders | Time reminders are **scheduled on the phone**: AlarmManager exact alarms (`setExactAndAllowWhileIdle`, `SCHEDULE_EXACT_ALARM`) fire them; WorkManager only reschedules and syncs. Alarms are re-registered on boot, after app updates and after every sync (someone else may change a shared task). The end-of-day summary is also computed and fired on the phone. FCM is only for events caused by someone else ("assigned to me") and a silent "data changed, sync now" nudge. *Decided 2026-11-28.* | Reminders work offline and when the server is down; no persistent live connection needed. |
| Shared module | `shared/`: the app's business rules (scheduling, repeats, and sharing helpers for the UI) as a plain Kotlin (JVM) module, **not** Kotlin Multiplatform. Use only pure-Kotlin libraries in it (kotlinx-datetime, kotlinx-serialization), no `java.*` APIs, so converting to KMP later is about a day's work. *Decided 2026-11-28.* | iOS is unproven; KMP adds Gradle setup and build time for no gain yet. |
| Databases | One Postgres server, two databases: **`whats_next`** (live) and **`whats_test`** (tests only). Django settings set `DATABASES['default']['TEST']['NAME'] = 'whats_test'`, so the test runner creates and drops it; never `whats_next`. One role, `whats_next`, owns both; it is dedicated to this project (not shared with the other Django app) and has CREATEDB for the test runner. *Decided 2026-11-28.* | Tests must never touch live data. |
| Migrations | **Forward-only.** A rollback, if ever needed, is a new migration. *Decided 2026-11-28.* | Focus on avoiding rollbacks rather than preparing for them. |
| Screenshot checks | **Roborazzi** screenshot tests on the JVM for automated checks against the prototype; the GPU-accelerated emulator for manual checks. *Decided 2026-11-28.* | Fast, no emulator in the test loop. |
| Admin access | Tailscale, for SSH and database UI. | Already on the server. |
| Push | Firebase Cloud Messaging (FCM), called from the server. | Required for Android push; free. Firebase is used for FCM only. |
| Database UI | pgAdmin / DBeaver / NocoDB over Tailscale. | Owner wants to manage the DB through a UI. |
| Repo | One repo: `app` (Android), `shared` (pure-Kotlin rules used by the app), `server` (Django). *Changed 2026-11-28.* | Rules testable without Android. |
| Who owns which rules | **Server (Django) owns access and permissions**: who can see or change a circle's data, who can be assigned. Its tests are the source of truth. **`shared/` owns scheduling and repeats** (Today views, buckets, overdue, the summary); the server only validates their shape. *Decided 2026-11-28.* | Permissions must be enforced where the data lives; scheduling runs on the phone because the app is offline-first. |
| API contract | The server publishes an **OpenAPI** schema (drf-spectacular); the app's Kotlin API client is generated from it, never hand-written. The schema file is committed; CI regenerates it (`manage.py spectacular --validate`) and fails on any difference; the Gradle build generates the client from the committed file. *Decided 2026-11-28.* | Two languages, one contract: a mismatch fails the build, not the user. |
| Workflow | Git is the source of truth. A server deploy, always via the deploy script: back up (`pg_dump`), pull, install requirements into the venv, `migrate`, `collectstatic`, restart. Static files for admin are served by WhiteNoise (no nginx). | Simple. |

## Deploy rules

- Every deploy backs up the database first (`pg_dump`), always. A schema change without a fresh backup is never allowed.
- No rollbacks by default: fix forward. If a release must be undone, write a new migration and deploy forward. Checking out an older commit is allowed only if no migration has run since.
- Every migration stays compatible with the previous release's code.

## How the project runs

- The owner has little time and wants the project built almost entirely by Claude ("vibe coded"), **without lowering quality**.
- Claude Code runs on the home server and is driven from the Claude app via Remote Control.
- The owner's touchpoints: product decisions, approving pull requests, trying builds on the phone.
- The owner's local machine is optional; builds happen on the server.

## Open, decide in the phase that needs them

- Backups: a separate backup policy, owned by the owner, outside this plan.
- Locked notes inside a circle: real encryption or a screen lock (Phase 6).
- The product gaps listed in `docs/product-questions.md`, each settled at the start of its phase.
