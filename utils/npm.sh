#!/usr/bin/env bash
# Run npm with the Node.js and npm versions pinned in mise.toml.
# Usage: utils/npm.sh NPM_ARGS...
# With mise, installs the pins if missing and puts them ahead of any other npm
# on PATH. Without mise, uses the node and npm already on PATH.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
if command -v mise >/dev/null; then
    mise -C "$root" install --quiet node npm
    pins=$(mise -C "$root" bin-paths node npm | paste -sd: -)
    export PATH="${pins:+$pins:}$PATH"
fi
exec npm "$@"
