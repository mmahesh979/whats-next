# Build plan

Each phase ends with something working on the owner's phone. Product questions are settled at the start of the phase that needs them.

| # | Phase | Contents | Done when |
|---|---|---|---|
| 0 | **Foundation** (current) | Repo with app, server, shared. Postgres + Ktor via systemd. Cloudflare Tunnel. Deploy script (backup, pull, build, restart). Android SDK command-line tools on the server. | The app on the phone shows a response from `/health` through the tunnel. |
| 1 | Data model + design system | Tables with tracked migrations. Shared Kotlin models. Ledger theme in Compose: tokens, three fonts, core components (checkbox, avatar, task row, toast, logo animation). | A static Today screen with fake data matches the prototype. |
| 2 | Sign-in + circles | Email sign-in, login tokens, hardening decision. Seed users and circles via the DB UI. Splash, sign-in, side menu, log out. | Each family member can sign in and sees their circles. |
| 3 | Tasks + lists (largest) | API, plus a local database on the phone designed for sync. Today, Tasks, Lists, task card, add flow, shopping items. Repeat and deadline rules in `shared`, with tests. | The family uses it as a shared to-do and shopping app. |
| 4 | Live updates | Instant sync between phones. Pull to sync, offline strip, Undo/Retry toasts. | An item added on one phone appears on another within seconds. |
| 5 | Notifications | Time reminders with Done/Snooze. "Assigned to me" via FCM. End-of-day summary, notification settings. | Reminders fire on time even when the phone is idle. |
| 6 | Notes | Markdown editor + floating toolbar, pin, lock. | Notes are in daily use. |
| 7 | Release v0.1.0 | Signed build, distribution, backup schedule, monitoring, family onboarding. | The family is on v0.1.0. |

Flexible: Notes can move earlier; phases 4 and 5 can swap.

After v0.1: home-screen widgets, offline sync (v2), iOS if and when.
