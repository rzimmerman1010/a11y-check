#!/usr/bin/env bash
# Thin wrapper around pa11y (https://github.com/pa11y/pa11y) — does the actual
# WCAG rule evaluation. This script only resolves local file paths to file://
# URLs (pa11y needs a URL) and forces JSON output for downstream parsing.
# Exit codes: 0 = no issues, 2 = issues found (not a crash), 1 = could not run.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: audit.sh <url-or-html-file> [WCAG2A|WCAG2AA|WCAG2AAA]" >&2
  exit 1
fi

TARGET="$1"
STANDARD="${2:-WCAG2AA}"

if [[ "$TARGET" != http://* && "$TARGET" != https://* ]]; then
  [[ -f "$TARGET" ]] || { echo "audit.sh: no such file: $TARGET" >&2; exit 1; }
  TARGET="file://$(cd "$(dirname "$TARGET")" && pwd)/$(basename "$TARGET")"
fi

npx -y pa11y@10 "$TARGET" --standard "$STANDARD" --runner htmlcs --runner axe \
  --include-warnings --reporter json
