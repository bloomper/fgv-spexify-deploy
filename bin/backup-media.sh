#!/usr/bin/env bash
# Copies the media that cannot be recreated (published and unpublished tracks, covers) and Navidrome's database (the
# users' stars and playlists) to off-host storage with restic. RESTIC_REPOSITORY and RESTIC_PASSWORD_FILE must be set,
# e.g. in the environment of the cron job.
set -euo pipefail

cd "$(dirname "$0")/.."
: "${RESTIC_REPOSITORY:?set RESTIC_REPOSITORY}"
: "${RESTIC_PASSWORD_FILE:?set RESTIC_PASSWORD_FILE}"

# The media folder: from the environment or .env, as in compose.yaml
MEDIA_DIR=${MEDIA_DIR:-$(sed -n 's/^MEDIA_DIR=//p' .env 2>/dev/null | tail -n 1 || true)}
MEDIA_DIR=${MEDIA_DIR:-./data/media}

restic backup --retry-lock 30m --tag spexify "$MEDIA_DIR/music" "$MEDIA_DIR/unpublished" "$MEDIA_DIR/covers" ./data/navidrome ./secrets/API_APP_PASSWORD_ENCRYPTION_KEY
restic forget --retry-lock 30m --tag spexify --keep-daily 14 --keep-weekly 8 --keep-monthly 12 --prune
