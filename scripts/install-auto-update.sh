#!/usr/bin/env bash
set -euo pipefail

UNIT_DIR="$HOME/.config/systemd/user"
mkdir -p "$UNIT_DIR"

cat >"$UNIT_DIR/browser-use-tailgate-update.service" <<'EOF'
[Unit]
Description=Update uv and Browser Harness
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=%h/.local/bin/uv self update
ExecStart=%h/.local/bin/uv tool install --python 3.12 --upgrade --force browser-harness
ExecStart=%h/.local/bin/browser-harness telemetry disable
EOF

cat >"$UNIT_DIR/browser-use-tailgate-update.timer" <<'EOF'
[Unit]
Description=Update Browser Use Tailgate dependencies daily

[Timer]
OnCalendar=daily
RandomizedDelaySec=30min
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now browser-use-tailgate-update.timer
systemctl --user start browser-use-tailgate-update.service
systemctl --user status browser-use-tailgate-update.timer --no-pager
