# Browser Use Tailgate

[![Browser Use Tailgate: route the browser, not the box](assets/browser-use-tailgate-cover.png)](assets/browser-use-tailgate-demo.mp4)

[Watch the editable HyperFrames project](https://hyperframes.dev/p/efe59886-c551-4ec7-9f8c-3184b9a67cfd).

Run Browser Use locally, then route only its dedicated Chromium through any
SSH host when a VPS address is blocked. Your machine's default route stays
untouched.

```text
browser-use
    └── Chromium ───────────────────────────────→ internet

browser-use --tailgate
    └── Chromium → SOCKS5 → SSH over Tailscale → exit host → internet

Git, Docker, SSH, package installs, and every other process stay direct.
```

## Requirements

- Linux with Bash, OpenSSH, curl, and systemd for the optional updater
- [`uv`](https://docs.astral.sh/uv/)
- Chromium installed by Playwright, or `BROWSER_USE_CHROME=/path/to/chrome`
- Key-only SSH access to an exit host
- Browser Harness, installed automatically by the setup script

The exit host can be a Tailscale device, ordinary SSH server, home computer,
or another machine whose public address is accepted by the target site.

## Install

```bash
git clone https://github.com/nerveband/browser-use-tailgate.git
cd browser-use-tailgate
./scripts/install.sh --ssh-target my-exit-host
```

`my-exit-host` should be a strict, key-only SSH alias in `~/.ssh/config`.
Browser Use Tailgate does not copy, request, or store private keys.

## Use

```bash
# Normal egress
browser-use <<'PY'
new_tab("https://example.com")
print(page_info())
PY

# Exit through the configured SSH host
browser-use --tailgate <<'PY'
new_tab("https://example.com")
print(page_info())
PY

# Compare routes
browser-use --status
browser-use --tailgate --status

# Clean shutdown
browser-use --stop
browser-use --tailgate --stop
```

## Automatic updates

```bash
./scripts/install-auto-update.sh
```

This adds a user-level daily systemd timer that updates `uv` and Browser
Harness. It does not restart browsers or change routing.

## Persistent sessions

Both commands run Chromium headlessly with `--headless=new`. They keep separate,
persistent profiles:

```text
~/.local/state/browser-use-local/chrome-profile
~/.local/state/browser-use-tailgate/chrome-profile
```

Cookies, local storage, IndexedDB, and other browser state normally survive a
browser stop and a host reboot. The next command recreates the disposable SSH
tunnel and opens the same tailgate profile. `--stop` does not erase either
profile.

Sites can still expire or revoke their own sessions, request MFA, or react to
an IP change. For the most reliable result, establish and reuse a site's login
through the same direct or tailgate route. Treat both profile directories as
sensitive credentials: do not commit, sync, or copy them while Chromium is
running.

## Codex plugin

The repository includes `.codex-plugin/plugin.json` and the
`browser-use-tailgate` skill. Install it from a local checkout or a plugin
marketplace that references this repository.

## Security model

- The host route table is never changed.
- CDP listens only on loopback.
- The SOCKS proxy listens only on loopback.
- SSH requires an already trusted host key and noninteractive key auth.
- Normal and tailgate browsers use separate profiles and daemons.
- Paid Browser Use Cloud is not started automatically.
- Chromium runs as the current unprivileged user. The wrappers use
  `--no-sandbox` because many headless Linux hosts disable unprivileged user
  namespaces; use a container or enable a supported Chromium sandbox if your
  threat model includes hostile sites.

## Why a wrapper?

Browser Harness remains unmodified and independently updateable. The wrapper
owns process startup and networking, which is the layer where proxy selection
belongs. No fork to maintain.

## License

MIT
