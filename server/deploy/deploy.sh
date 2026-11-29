#!/usr/bin/env bash
# Deploy GitHub main to the live checkout: back up, update, migrate, restart, check.
# Usage: server/deploy/deploy.sh   (from any checkout; it always deploys origin/main)
set -euo pipefail

main() {
  local repo="https://github.com/mmahesh979/whats-next.git"
  local live="$HOME/.local/share/whats-next/live"
  local env_file="$HOME/.config/whats-next/server.env"
  local backups="$HOME/backups/whats-next"
  local unit="whats-next.service"
  local port=8000

  [[ -r "$env_file" ]] || { echo "Missing $env_file" >&2; exit 1; }
  local db_url
  db_url=$(grep '^DATABASE_URL=' "$env_file" | cut -d= -f2-)

  echo "==> Backing up the database"
  mkdir -p "$backups"
  local dump
  dump="$backups/whats_next-$(date +%Y%m%d-%H%M%S).dump"
  pg_dump --format=custom --file="$dump" "$db_url"
  echo "    $dump ($(du -h "$dump" | cut -f1))"

  echo "==> Updating the live checkout to origin/main"
  if [[ ! -d "$live/.git" ]]; then
    mkdir -p "$(dirname "$live")"
    git clone --quiet "$repo" "$live"
  fi
  git -C "$live" fetch --quiet origin main
  git -C "$live" checkout --quiet --detach origin/main
  echo "    $(git -C "$live" log -1 --format='%h %s')"

  cd "$live/server"
  echo "==> Installing requirements"
  uv sync --quiet --frozen --no-dev

  echo "==> Migrating"
  WHATSNEXT_ENV_FILE="$env_file" .venv/bin/python manage.py migrate --noinput
  echo "==> Collecting static files"
  WHATSNEXT_ENV_FILE="$env_file" .venv/bin/python manage.py collectstatic --noinput --verbosity 0

  echo "==> Restarting $unit"
  mkdir -p "$HOME/.config/systemd/user"
  install -m 644 deploy/whats-next.service "$HOME/.config/systemd/user/$unit"
  systemctl --user daemon-reload
  systemctl --user enable --quiet "$unit"
  systemctl --user restart "$unit"

  echo "==> Health check"
  local i
  for i in $(seq 1 20); do
    if curl -fsS "http://127.0.0.1:$port/api/health" 2>/dev/null; then echo; echo "Deployed."; return 0; fi
    sleep 0.5
  done
  echo "Health check failed. Logs: journalctl --user -u $unit -n 50" >&2
  exit 1
}

main "$@"
