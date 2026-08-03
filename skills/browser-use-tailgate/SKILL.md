---
name: browser-use-tailgate
description: Control a local Chromium through Browser Harness, optionally routing only browser traffic through an SSH or Tailscale exit host.
---

# Browser Use Tailgate

Use direct HTTP tools for ordinary public pages. Use `browser-use` when a task
needs JavaScript, interaction, screenshots, or a persistent browser.

Normal egress:

```bash
browser-use <<'PY'
new_tab("https://example.com")
print(page_info())
PY
```

Opt-in tailgate egress:

```bash
browser-use --tailgate <<'PY'
new_tab("https://example.com")
print(page_info())
PY
```

Check and clean up with `browser-use --status`, `browser-use --stop`,
`browser-use --tailgate --status`, and `browser-use --tailgate --stop`.

The tailgate command changes only the dedicated browser's proxy. Never change
the host default route. Stop for passwords, MFA, consent, or ambiguous account
selection. Never start paid Browser Use Cloud unless the user asks for it.

Both modes use headless Chromium and retain separate profiles across stops and
reboots. Reuse the same route for an authenticated site. Treat profile data as
sensitive, and never promise persistence beyond the site's own session policy.
