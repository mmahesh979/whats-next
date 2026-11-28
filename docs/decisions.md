# Decisions

Settled on 2026-11-28 with the owner. Change a decision only by editing this file, with the date and the reason.

## Stack

| Area | Decision | Why |
|---|---|---|
| App | Native Android: Kotlin + Jetpack Compose | Android is the primary target. Elegant custom UI, home-screen widgets and deep phone integration (reminders, notifications) matter most. iOS is "if and when", via Kotlin Multiplatform. |
| Backend | Own server: Kotlin (Ktor) + Postgres | One language end to end, shared models and rules. Email-only sign-in and the v2 sync design fit a custom backend better than Supabase. Far less to run than self-hosted Supabase. |
| Hosting | Owner's bare-metal Ubuntu home server. Ktor runs as a **systemd service**, Postgres installed with apt. **No Docker.** | Simple, light, owner preference. |
| Environments | **One** server, one database, one app config. No separate dev/prod. | Side project. Add a dev instance later if the family relies on it. |
| Public access | Cloudflare Tunnel hostname for the API (all phones). | No open router ports. |
| Admin access | Tailscale, for SSH and database UI. | Already on the server. |
| Push | Firebase Cloud Messaging (FCM), called from the server. | Required for Android push; free. Firebase is used for FCM only. |
| Database UI | pgAdmin / DBeaver / NocoDB over Tailscale. | Owner wants to manage the DB through a UI. |
| Repo | One repo, three parts: `app` (Android), `server` (Ktor), `shared` (Kotlin models and rules used by both). | Rules written once. |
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

- Sign-in hardening: the server is now public, so email-only sign-in is a real exposure (Phase 2).
- Locked notes inside a circle: real encryption or a screen lock (Phase 6).
- The product gaps listed in `docs/product-questions.md`, each settled at the start of its phase.
