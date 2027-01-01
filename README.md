# What's Next

A small, calm app for a household to share what needs doing: tasks, shopping lists and notes, organised around the people you live with.

- **Today**: what's on for you and the people you share with, by day, week or month.
- **Tasks**: one-off tasks with a loose or exact deadline, or tasks that repeat daily, weekly or monthly. Assign them to yourself, share them, or hand them to someone else.
- **Lists**: task lists and shopping lists, personal or shared with a circle.
- **Notes**: Markdown notes, pinned or locked.
- **Reminders**: on-time reminders and an end-of-day summary.

It works offline and syncs when it can.

## Stack

| Part | Tech |
|---|---|
| `app/` | Android, Kotlin, Jetpack Compose, Room |
| `shared/` | Kotlin: scheduling and repeat rules |
| `server/` | Django, Django REST Framework, PostgreSQL |

## Building

- **App:** JDK 21 and the Android SDK (platform 37.2), with `sdk.dir` in `local.properties`. Run `./gradlew assembleDebug lint test`.
- **Server:** Python 3.14 and [uv](https://docs.astral.sh/uv/). In `server/`, run `uv run python manage.py test`. It needs PostgreSQL, and settings come from an env file (see `server/whatsnext/settings.py`).

## Status

Early development. Not yet ready for general use.
