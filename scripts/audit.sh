#!/usr/bin/env bash
# Thin wrapper around pa11y (https://github.com/pa11y/pa11y) — does the actual
# WCAG rule evaluation. This script only resolves local file paths to file://
# URLs (pa11y needs a URL) and forces JSON output for downstream parsing.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "usage: audit.sh <url-or-html-file> [WCAG2A|WCAG2AA|WCAG2AAA]" >&2
  exit 1
fi

TARGET="$1"
STANDARD="${2:-WCAG2AA}"

if [[ "$TARGET" != http://* && "$TARGET" != https://* ]]; then
  TARGET="file://$(cd "$(dirname "$TARGET")" && pwd)/$(basename "$TARGET")"
fi

npx -y pa11y "$TARGET" --standard "$STANDARD" --reporter json
