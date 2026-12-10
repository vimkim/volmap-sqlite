#!/usr/bin/env bash
# Serve a frozen SQLite database with the debug Inspector build.
# Usage: utils/web.sh DATABASE [INSPECTOR_ARGS...]
# Binds VOLMAP_LISTEN (default 0.0.0.0:3000) unless the arguments pass --listen.
set -euo pipefail

if [ "$#" -eq 0 ]; then
    echo "usage: $0 DATABASE [INSPECTOR_ARGS...]" >&2
    exit 2
fi

binary=./target/debug/volmap-sqlite
for argument in "$@"; do
    case "$argument" in
        --listen|--listen=*) exec "$binary" "$@" ;;
    esac
done
exec "$binary" --listen "${VOLMAP_LISTEN:-0.0.0.0:3000}" "$@"
