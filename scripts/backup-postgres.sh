#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${DATABASE_URL:?DATABASE_URL is required}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/tyrelink}"
mkdir -p "$BACKUP_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
tmpfile=$(mktemp "$BACKUP_DIR/.tyrelink-XXXXXXXX.dump")
trap 'rm -f "$tmpfile"' EXIT
PGDATABASE="$DATABASE_URL" pg_dump --format=custom --file="$tmpfile"
pg_restore --list "$tmpfile" >/dev/null
mv "$tmpfile" "$BACKUP_DIR/tyrelink-$STAMP.dump"
find "$BACKUP_DIR" -type f -name 'tyrelink-*.dump' -mtime +14 -delete
