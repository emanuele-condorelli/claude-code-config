# Changelog

Format: newest first. Each entry says what changed and how it was checked.

## Unreleased

- Fix: tool-count command in `docs/prompt-budget-method.md` dropped every tool with a hyphen in its name (hid 8.3% of calls in one setup, `measured`). Pattern corrected; two sanity checks added.
- Fix: security baseline had `git` and system-tool rules only for the Bash tool. Added the `PowerShell(...)` copies and `ask` rules; documented that a `Bash(...)` rule does not cover PowerShell (`measured`) and that `Read`/`Edit` deny rules do not stop `cat` through the shell (`measured`).
- Fix: unified the `editor` / `coder` threshold (5 files), removed wording that said "three" sources and listed four, added the missing hook-install step to the Quick start, removed duplicated and personal lines from the templates and `rules/code.md`.

- Initial public release.
  - Security baseline (`permissions.deny` / `ask`, bypass-mode lock), global and project `CLAUDE.md` templates, code rules, 11 subagents, notification hook example.
  - Docs: security model, prompt-budget method, working principles.
  - Checked: `settings` example parses as valid JSON; a scripted scan of the repository found no personal paths, names, addresses or project identifiers.
