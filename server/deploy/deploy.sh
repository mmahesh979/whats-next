#!/usr/bin/env bash
# Deploy GitHub main to the live checkout: back up, update, migrate, restart, check.
# Usage: server/deploy/deploy.sh   (from any checkout; it always deploys origin/main)
# If anything fails after the code is updated, it rolls the code back to the previous
# commit and restarts. Migrations are never reversed: each release's schema must work
# with the previous release's code.
#
# The whole script is one { } block, so bash has read all of it before it runs,
# and updating this file mid-deploy (it lives in the live checkout) is safe.
{
set -Eeuo pipefail  # -E: the ERR trap also fires inside functions
umask 077

repo="https://github.com/mmahesh979/whats-next.git"
live="$HOME/.local/share/whats-next/live"
env_file="$HOME/.config/whats-next/server.env"
backups="$HOME/backups/whats-next"
keep_backups=30
unit="whats-next.service"
port=8000  # keep in sync with --bind in whats-next.service
uv=$(command -v uv || echo "$HOME/.local/bin/uv")  # on PATH (e.g. /usr/local/bin), else the per-user install

die() { echo "Error: $*" >&2; exit 1; }

[[ -r "$env_file" ]] || die "missing $env_file"
[[ -x "$uv" ]] || die "uv not found on PATH or at $HOME/.local/bin/uv"
command -v pg_dump >/dev/null || die "pg_dump not found"

# Split DATABASE_URL into libpq variables so the password never appears in argv (ps).
db_url=$(grep -m1 '^DATABASE_URL=' "$env_file" | cut -d= -f2-) || die "DATABASE_URL not set in $env_file"
for q in '"' "'"; do [[ $db_url == "$q"*"$q" ]] && db_url=${db_url:1:-1}; done
[[ $db_url != *\?* ]] || die "DATABASE_URL query parameters aren't supported by the backup step"
mapfile -t db < <(python3 -I -c '
import sys, urllib.parse as u
p = u.urlsplit(sys.stdin.read().strip())
for v in (p.hostname or "", p.port or 5432, u.unquote(p.username or ""), u.unquote(p.password or ""), p.path.lstrip("/")):
    print(v)
' <<<"$db_url")
[[ ${#db[@]} -eq 5 && -n "${db[4]}" ]] || die "could not parse DATABASE_URL"

mkdir -p "$backups"
exec 9>"$backups/.deploy.lock"
flock -n 9 || die "another deploy is running"

echo "==> Backing up the database"
rm -f "$backups"/*.dump.tmp
dump="$backups/whats_next-$(date +%Y%m%d-%H%M%S).dump"
PGHOST="${db[0]}" PGPORT="${db[1]}" PGUSER="${db[2]}" PGPASSWORD="${db[3]}" PGDATABASE="${db[4]}" \
  pg_dump --format=custom --file="$dump.tmp"
pg_restore --list "$dump.tmp" >/dev/null || die "backup $dump.tmp is unreadable"
mv "$dump.tmp" "$dump"
unset db
echo "    $dump ($(du -h "$dump" | cut -f1))"
ls -1t "$backups"/whats_next-*.dump | tail -n +$((keep_backups + 1)) | xargs -r rm --

echo "==> Updating the live checkout to origin/main"
if [[ ! -d "$live/.git" ]]; then
  mkdir -p "$(dirname "$live")"
  git clone --quiet "$repo" "$live"
  prev=""
else
  prev=$(git -C "$live" rev-parse HEAD)
fi
git -C "$live" fetch --quiet origin main
git -C "$live" checkout --quiet --detach origin/main
echo "    $(git -C "$live" log -1 --format='%h %s')"

restart() {
  mkdir -p "$HOME/.config/systemd/user"
  install -m 644 "$live/server/deploy/whats-next.service" "$HOME/.config/systemd/user/$unit"
  systemctl --user daemon-reload
  systemctl --user enable --quiet "$unit"
  systemctl --user restart "$unit"
}

rollback() {
  trap - ERR
  echo "==> Deploy failed; rolling the code back" >&2
  if [[ -z "$prev" ]]; then
    echo "    First deploy, nothing to roll back to. Logs: journalctl --user -u $unit -n 50" >&2
    exit 1
  fi
  rollback_failed() { echo "ROLLBACK FAILED at: $1. Service state unknown; check journalctl --user -u $unit" >&2; exit 2; }
  git -C "$live" checkout --quiet --detach "$prev" || rollback_failed "git checkout $prev"
  cd "$live/server"
  "$uv" sync --quiet --locked --no-dev || rollback_failed "uv sync"
  .venv/bin/python manage.py collectstatic --noinput --verbosity 0 || rollback_failed "collectstatic"
  restart || rollback_failed "restart"
  echo "    Back on $(git -C "$live" log -1 --format='%h %s'). Logs: journalctl --user -u $unit -n 50" >&2
  exit 1
}
trap rollback ERR

cd "$live/server"
export WHATSNEXT_ENV_FILE="$env_file"
echo "==> Installing requirements"
"$uv" sync --quiet --locked --no-dev

echo "==> Migrating"
.venv/bin/python manage.py migrate --noinput
echo "==> Collecting static files"
.venv/bin/python manage.py collectstatic --noinput --verbosity 0

echo "==> Restarting $unit"
restart

echo "==> Health check"
healthy=0
for _ in $(seq 1 20); do
  if curl -fsS "http://127.0.0.1:$port/api/health" 2>/dev/null; then healthy=1; echo; break; fi
  sleep 0.5
done
if [[ $healthy -ne 1 ]]; then echo "Health check failed" >&2; rollback; fi
trap - ERR
echo "Deployed."
exit 0
}
