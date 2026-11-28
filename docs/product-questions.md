# Product questions

Gaps found reviewing the prototype against the handoff. Settle each at the start of the phase that needs it; record the answer here and update the handoff.

## Phase 2 · Sign-in and circles
- ~~Sign-in hardening~~ Settled 2026-11-28: email + admin-set passcode, rate limited with backoff (`decisions.md`).
- Per-email backoff lets anyone who knows a family email lock that person out for a while. Acceptable, or back off per IP only?
- "This email isn't set up" tells anyone on the public URL which emails exist. Switch to one message, "Email or passcode is wrong"? (Changes the prototype's sign-in errors.)
- What happens when someone is removed from a circle (their tasks, assignments)?
- Which circle owns the built-in "Shopping list" for a user in two circles, or none?

## Phase 3 · Tasks and lists
- **Drag-to-reassign** exists in the prototype (long-press a task on Today, drop on another person) but not the handoff. In scope? Does it notify?
- No way to move a task to another list. Needed?
- One tick for everyone? Completion is stored once per task (and once per date for repeats), so one person ticking a shared task ticks it for all.
- Who can edit or delete what in a circle (lists, others' tasks, shared notes)?
- Changing a list's circle silently drops people who aren't in the new circle, and moving a personal list into a circle exposes it. Confirm first?
- Expired buckets vanish: an undone "This week" or "This month" task disappears once the period ends. Rollover rule?
- Week/Month views: daily tasks don't count; a monthly task on a date inside the week doesn't show in Week; ticking a weekly task in Week view ticks the "next unticked" day. Intended?
- Swipe right on an exact-date task replaces the date with a bucket, and Month wraps back to Today. Intended?
- Server rejections under offline-first: when the server refuses a synced edit (e.g. you were removed from the circle), revert it on the phone and say so? What does the "Couldn't save" + Retry toast mean now that local saves can't fail?
- Conflicts on tasks and lists: two people edit the same task offline. Last write wins per field, or per record?
- Time zones: "today", completion dates and the summary use device local time.
- Android: the left-edge swipe for the side menu conflicts with the system Back gesture. Add a visible menu button.

## Phase 4 · Live updates
- ~~Undo vs sync~~ Settled 2026-11-28 by offline-first: destructive writes wait in the outbox for the 5 s undo window.
- Two people editing the same note: last write wins, or lock while editing?

## Phase 5 · Notifications
- Shared tasks: do all assignees get reminders? Does "Done" from a notification tick it for everyone?
- A time on a bucket deadline ("This week · 11:00"): which day does it fire?
- Does muting a circle also mute your own reminders for tasks in it?
- Exact alarms need a separate Android permission; without it reminders can arrive minutes late. Acceptable?
- The prototype shows an iOS permission dialog; Android's differs and is worded by the OS.

## Phase 6 · Notes
- Locked notes in a circle: if I lock a family note with my password, can others read it? Real encryption (then "not even us" holds, nobody else can read it) or a screen lock (simpler; the server holds plain text).
