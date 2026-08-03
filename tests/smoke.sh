#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
bash -n "$ROOT/bin/browser-use" "$ROOT/bin/browser-use-tailgate"
bash -n "$ROOT/scripts/install.sh" "$ROOT/scripts/install-auto-update.sh" "$ROOT/scripts/uninstall.sh"
grep -q 'StrictHostKeyChecking=yes' "$ROOT/bin/browser-use-tailgate"
grep -q 'proxy-server="socks5://' "$ROOT/bin/browser-use-tailgate"
grep -q 'BU_NAME=tailgate' "$ROOT/bin/browser-use-tailgate"
if rg -n '100\.[0-9]+\.[0-9]+\.[0-9]+|SHAMS|nerveband|ashrafali|wavedepth\.com' "$ROOT" \
  --glob '!video/index.html' --glob '!video/node_modules/**' --glob '!README.md' --glob '!tests/smoke.sh'; then
  printf 'Private deployment identifier found.\n' >&2
  exit 1
fi
printf 'smoke tests passed\n'
