#!/usr/bin/env bash
# Regenerate the README "How it works" diagram from its Archify source.
# Usage: utils/readme-diagrams.sh
# ARCHIFY overrides the Archify skill directory (default: ~/.agents/skills/archify).
set -euo pipefail

archify="${ARCHIFY:-$HOME/.agents/skills/archify}"
source_json=assets/readme/source/how-it-works.json
work=.archify/readme-diagrams
html="$work/how-it-works.html"

if [ ! -f "$archify/bin/archify.mjs" ]; then
    echo "archify not found at $archify; set ARCHIFY to the skill directory" >&2
    exit 2
fi

rm -rf "${work:?}"
mkdir -p "$work"
node "$archify/bin/archify.mjs" finalize architecture "$source_json" "$html" \
    --repo-root . --quality showcase --json
for theme in light dark; do
    target="assets/readme/how-it-works-$theme.svg"
    rm -f "${target:?}"
    node "$archify/bin/export-svg.mjs" "$html" "$target" "$theme"
done
rm -rf "${work:?}"
