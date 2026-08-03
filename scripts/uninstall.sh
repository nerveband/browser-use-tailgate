#!/usr/bin/env bash
set -euo pipefail

browser-use --stop 2>/dev/null || true
browser-use --tailgate --stop 2>/dev/null || true
systemctl --user disable --now browser-use-tailgate-update.timer 2>/dev/null || true
rm -f "$HOME/.local/bin/browser-use" "$HOME/.local/bin/browser-use-tailgate"
rm -f "$HOME/.config/systemd/user/browser-use-tailgate-update.service"
rm -f "$HOME/.config/systemd/user/browser-use-tailgate-update.timer"
systemctl --user daemon-reload
printf 'Removed Browser Use Tailgate commands and updater. Profiles remain under ~/.local/state.\n'
