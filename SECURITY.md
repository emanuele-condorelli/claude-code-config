# Security

This repository contains configuration and documentation, not an executable product. The one script (`examples/hooks/notify.ps1`) only shows a desktop notification.

## Reporting a weakness

If you find a rule here that fails to protect what it claims to (a `deny` pattern that can be bypassed, a rule in the templates that weakens a control), open a **private security advisory** on this repository (GitHub: Security → Report a vulnerability). Do not open a public issue for a bypass.

Include: the rule, how you bypassed it, the Claude Code version, and the OS.

## What this repo does not promise

- It does not make a session safe. It reduces specific, named risks (see `docs/security-model.md`).
- Permission rules are matched on command text. A determined bypass of a pattern is possible; the baseline stops the common accidents and the lazy injections.
- Nothing here replaces a sandbox, a separate OS account, or review of what you install.
