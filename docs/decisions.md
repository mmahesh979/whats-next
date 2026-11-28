# Decisions

Settled on 2026-11-28 with the owner. Change a decision only by editing this file, with the date and the reason.

## Stack

| Area | Decision | Why |
|---|---|---|
| App | Native Android: Kotlin + Jetpack Compose | Android is the primary target. Elegant custom UI, home-screen widgets and deep phone integration (reminders, notifications) matter most. iOS is "if and when", via Kotlin Multiplatform. |
| Backend | Own server: **Django + Django REST Framework** + Postgres. A standalone Django project with its own database and service, separate from the owner's other Django web app. *Changed 2026-11-28: was Kotlin (Ktor).* | With offline-first and on-phone reminders the server is thin (sign-in, sync, permissions, FCM), so sharing Kotlin rules with it gains little. Django brings the admin UI (users, circles, passcode resets), auth and throttling libraries and generated migrations, and matches the owner's other web app: one server stack. Scales comfortably past 10k users; at that size hosting and accounts are the limits, not the framework. Still a custom backend rather than Supabase, as before. |
| Hosting | Owner's bare-metal Ubuntu home server. Django (gunicorn) runs as a **systemd service**, Postgres installed with apt. **No Docker.** | Simple, light, owner preference. |
| Environments | **One** server, one live database, one app config. No separate dev/prod (tests use their own database, see Databases). | Side project. Add a dev instance later if the family relies on it. |
| Public access | **Tailscale Funnel** hostname (`*.ts.net`) for the API (all phones). *Changed 2026-11-28: was Cloudflare Tunnel.* | No open router ports, no domain needed, Tailscale is already on the server. Traffic is small JSON, far below Funnel's bandwidth limits. Move to Cloudflare Tunnel if we buy a domain or start serving large files. |
| Sign-in | Email + a **static one-time-set passcode** per user, set by the admin and stored hashed. Rate limited per email and per IP, with exponential backoff on failures. Success returns a long-lived session token. *Decided 2026-11-28.* | Email-only is unsafe on a public URL. This is the interim; a proper login module comes later. |
| Data on the phone | **Offline-first.** The phone's local database (Room) is what the screens read; every write goes to the local DB plus an outbox, and a sync worker pushes and pulls. *Changed 2026-11-28: was online-only, offline sync in v2.* | A home server has outages; online-only would lose edits. Retrofitting later means rewriting every screen. Undo becomes "hold the write in the outbox for 5 s". |
| Reminders | Time reminders are **scheduled on the phone** (AlarmManager / WorkManager). FCM is only for events caused by someone else ("assigned to me") and a silent "data changed, sync now" nudge. *Decided 2026-11-28.* | Reminders work offline and when the server is down; no persistent live connection needed. |
| Shared module | `shared/`: the app's business rules (scheduling, repeats, sharing) as a plain Kotlin (JVM) module, **not** Kotlin Multiplatform. Use only pure-Kotlin libraries in it (kotlinx-datetime, kotlinx-serialization), no `java.*` APIs, so converting to KMP later is about a day's work. *Decided 2026-11-28.* | iOS is unproven; KMP adds Gradle setup and build time for no gain yet. |
| Databases | One Postgres server, two databases: **`whats_next`** (live) and **`whats_test`** (tests only; tests may wipe it freely). Same owner role for both, for now. *Decided 2026-11-28.* | Tests empty tables between cases; they must never run against live data. |
| Migrations | **Forward-only.** A rollback, if ever needed, is a new migration. *Decided 2026-11-28.* | Focus on avoiding rollbacks rather than preparing for them. |
| Screenshot checks | **Roborazzi** screenshot tests on the JVM for automated checks against the prototype; the GPU-accelerated emulator for manual checks. *Decided 2026-11-28.* | Fast, no emulator in the test loop. |
| Admin access | Tailscale, for SSH and database UI. | Already on the server. |
| Push | Firebase Cloud Messaging (FCM), called from the server. | Required for Android push; free. Firebase is used for FCM only. |
| Database UI | pgAdmin / DBeaver / NocoDB over Tailscale. | Owner wants to manage the DB through a UI. |
| Repo | One repo: `app` (Android), `shared` (pure-Kotlin rules used by the app), `server` (Django). *Changed 2026-11-28.* | Rules testable without Android. |
| API contract | The server publishes an **OpenAPI** schema (drf-spectacular); the app's Kotlin API client is generated from it, never hand-written. *Decided 2026-11-28.* | Two languages, one contract: a mismatch fails the build, not the user. |
| Workflow | Git is the source of truth. Server deploys by pull, build, restart. | Simple. |

## Deploy rules

- Every deploy backs up the database first (`pg_dump`), always. A schema change without a fresh backup is never allowed.
- Rollback = check out the previous commit, rebuild, restart.

## How the project runs

- The owner has little time and wants the project built almost entirely by Claude ("vibe coded"), **without lowering quality**.
- Claude Code runs on the home server and is driven from the Claude app via Remote Control.
- The owner's touchpoints: product decisions, approving pull requests, trying builds on the phone.
- The owner's local machine is optional; builds happen on the server.

## Open, decide in the phase that needs them

- Backups: a separate backup policy, owned by the owner, outside this plan.
- Locked notes inside a circle: real encryption or a screen lock (Phase 6).
- The product gaps listed in `docs/product-questions.md`, each settled at the start of its phase.
