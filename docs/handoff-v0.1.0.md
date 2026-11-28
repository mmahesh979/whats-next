# What's next — v0.1.0 developer handoff

**Design source of truth:** `design/Whats Next App v2.dc.html` in this repo (a copy of https://claude.ai/code/artifact/b9f70285-9847-486d-8aa3-1b3961cd1520). "Whats Next App v2" is the clickable prototype; "Design Language" holds the logo and style guide. If this doc and the prototype disagree, the prototype wins; flag the mismatch.

**Audience:** internal release for the owner and family. Users and circles are created on the backend. No sign-up, invites or circle management in the app.

---

## 1. Scope

**In v0.1.0:** tasks, lists (task lists and shopping lists), notes, circles (read-only membership), reminders/notifications, email + passcode sign-in.

**Out (deliberately):** events/calendar, search, settings beyond notifications, invites and circle management, phone sign-in, OTP, dark mode, morning brief. (Offline sync moved **in**, 2026-11-28: the app is offline-first, see `decisions.md`.)

**Deferred, decide after using the MVP:** the swipe/time model for repeating tasks. (Retry/revert of edits moved to the Phase 3 product questions: with offline-first, offline edits never revert; only server rejections can.)

## 2. Data model

| Entity | Fields |
|---|---|
| **User** | id, email, name, initials, colour (one per person, constant across circles). Initials and colour are assigned by the backend. |
| **Circle** | id, name, monogram (e.g. SF, FM), members[]. A user can be in several circles. |
| **List** | id, name, type (`tasks` \| `shopping`), circle (null = personal), colour hue, built-in flag, all-repeat flag (Daily tasks: every task repeats daily). Built-ins: "Daily tasks" (personal) and "Shopping list". |
| **Task** | id, title, list, people[], rule (`once` \| `daily` \| `weekly` \| `monthly`), days[] (weekly), dates of month[] (monthly), time, deadline (exact date **or** a bucket: today / this week / this month), done. |
| **Repeat completion** | per occurrence: (task id, date) → done. A repeating task is never "completed", only done for a day. |
| **Shopping item** | id, list, title, quantity, unit (PCS, KG, G, L, ML, PACK), bought. |
| **Note** | id, title, markdown body, circle (null = personal), pinned, locked, edited at. |

**Sharing rules (one rule each):**
- A list or note is **personal** or belongs to **one circle**; everyone in that circle can see it. No per-list or per-note member picking.
- **Assigning is the only per-task choice** ("For"): only you = personal; you + others = **shared**; others only = **assigned**. Only members of the list's circle can be picked. A task always has at least one person.
- Notes password: one password per user locks every locked note; unlocked notes stay open for the session; it cannot be recovered.

**Records support offline-first sync:** client-generated ids, `updated_at` + version on every record, soft-delete (tombstones).

## 3. Screens and flows

**Opening:** splash (logo, squares swapping, on Rule #DDE2E8) → sign-in if logged out (email + passcode, checked against the user table; errors: invalid email, wrong passcode, too many attempts (wait and retry), "This email isn't set up · check with your admin", can't connect → "Try again") → Today. Logged-in users go splash → Today. Log out is in the side menu.

**Today**
- Date line (tap: week strip; "Open month →": month calendar). Counts: Today / This week / Month — your tasks, done/total; tapping switches the range.
- **Grouped by: Person** (default) — you first, then everyone you share a circle with. A task shared by two people appears under both. Cards show the circle chip and avatars of the *other* people on the task only.
- **Grouped by: Circle** — Personal, then each circle as one flat list. Cards show avatars of others on the task; your-only tasks show none.
- Empty: "Nothing on today." / "All done for today."

**Task card** (same everywhere): tap tick; tap row to expand (edit title, Repeat or Deadline, For, Delete). Swipe right cycles Today → Week → Month (not on repeating tasks); swipe left clears deadline/repeat. On the **Tasks tab**, swiping left on a completed task removes it.

**Tasks tab:** all task lists, each with completed tasks at its bottom. **Show: All / Open** (top right). "Clear all completed · n" (red outline) at the end of the page in All.

**Lists tab:** Personal, then one section per circle. List detail: add field, items; shopping items have quantity/unit; ⋯ menu: Edit list, Clear completed/bought, Delete list (not for built-ins). New/edit list: name, type, **List for**: Personal / circle.

**Notes:** markdown with a floating toolbar while editing; hold and drag to pin/unpin; ⋯ menu: **Note for** (Personal / circle), Lock, Delete. Locked notes show dots until unlocked.

**Add (+):** tap = new task; hold = pick Task / Shopping item / Note. List picker grouped Personal → each circle. **For** row appears once a circle list is picked. "More" = Repeat / Deadline controls.

**Side menu** (swipe from left edge): you, each circle (chip + members; you in black, others grey), Notifications, Note Lock & Password, Log out, version.

**Pull to sync** on Today, Tasks, Lists, Notes: logo grows with the pull, swaps while syncing; toast "Synced · up to date" or "Can't sync · you're offline".

## 4. Notifications

- **Task reminders:** tasks with a time notify at that time (◔ marks them). Actions: **Done**, **Snooze 1 hr**. Tap opens Today with the task expanded. Plain notifications (time-sensitive), not alarms.
- **Assigned to me:** "Meera gave you a task · <title> · <list>".
- **End-of-day summary:** default 21:00, "Today: 3 done, 4 left" / "Everything done. Nice."
- **Permission:** asked the first time a task gets a time ("Want a reminder at 06:30?" → OS prompt). Declined → "Reminders are off" in the side menu.
- **Settings sheet** (side menu → Notifications): switches for Task reminders, Assigned to me, End-of-day summary (+ time), and a mute per circle.

## 5. Feedback states

- **Toast** (bottom): Undo for destructive actions (5 s): delete task/note/list, clear completed, clear deadline/repeat, remove completed. "Couldn't save" with Retry.
- **Offline strip** under the status bar. Edits are kept on the phone and sync when back online, so the prototype's "CHANGES WON'T SAVE" wording must change (e.g. "YOU'RE OFFLINE · CHANGES WILL SYNC LATER"). *Mismatch with prototype, flagged 2026-11-28.*
- **Empty states:** Today, Tasks ("No tasks yet." + Add a task), empty list, Notes.

## 6. Design system ("Ledger")

- **Tokens** live in `design/tokens.css`: Paper #F5F7F9, Sheet #FFF, Wash #E6EAEF, Rule #DDE2E8, Line #CFD5DC, Mute #B4BBC3, Ink 3 #8A929C, Ink 2 #4A525C, Ink #111418, Red oklch(0.52 0.14 25). Ticked box = Ink 3 fill, black outline, white tick.
- **Person colours** (avatars): oklch(0.54 0.13 h) with h = 30, 285, 160, 345, 75 … assigned by the backend.
- **Type:** Newsreader (headings), Helvetica Neue (body), IBM Plex Mono (meta, labels, counts).
- **Shape:** 0–2 px radius, hairline rules not cards, square task checks, round shopping checks.
- **Logo:** two squares, filled = now, outlined = next; animates by swapping (0.9 s ease-in-out, alternate) for splash and every loader.

**Reusable components in the prototype:** TaskCard, Mark (logo), StatusBar (+offline strip), Avatar, Checkbox, ToastAction (Undo/Retry), PullSync, NoteRow, NoteMeta, Segs (inline markdown), QtyEditor, ForPicker, Segmented, Switch, Dropdown ("LABEL value ▾").

## 7. Notes for the build

- The prototype's logic (filters, counts, scheduling) is illustrative; rebuild it properly against the data model above.
- Tappable elements in the prototype are spans with `role="button"`; use real buttons in the app.
- Sample data (Sharma family, Flatmates) is demo only. The "Bank & Wi-Fi" note contains placeholder values.
- Sign-in: email + an admin-set passcode, rate limited with exponential backoff (`decisions.md`). The prototype's sign-in screen has email only: add a passcode field. *Mismatch with prototype, flagged 2026-11-28.*
