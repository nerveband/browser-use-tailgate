#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="${HOME}/.config/browser-use-tailgate"
SSH_TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ssh-target) SSH_TARGET="${2:?missing SSH target}"; shift 2 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; exit 2 ;;
  esac
done

command -v uv >/dev/null || { printf 'Install uv first: https://docs.astral.sh/uv/\n' >&2; exit 1; }
uv tool install --python 3.12 --upgrade --force browser-harness
browser-harness telemetry disable

mkdir -p "$BIN_DIR" "$CONFIG_DIR"
install -m 0755 "$ROOT/bin/browser-use" "$BIN_DIR/browser-use"
install -m 0755 "$ROOT/bin/browser-use-tailgate" "$BIN_DIR/browser-use-tailgate"

if [[ -n "$SSH_TARGET" ]]; then
  printf 'TAILGATE_SSH_TARGET=%q\n' "$SSH_TARGET" >"$CONFIG_DIR/config.env"
  chmod 600 "$CONFIG_DIR/config.env"
elif [[ ! -f "$CONFIG_DIR/config.env" ]]; then
  printf '# TAILGATE_SSH_TARGET=my-exit-host\n' >"$CONFIG_DIR/config.env"
  chmod 600 "$CONFIG_DIR/config.env"
fi

printf 'Installed browser-use and browser-use-tailgate in %s\n' "$BIN_DIR"
printf 'Run: browser-use --status\n'
