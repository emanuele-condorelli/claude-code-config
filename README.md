# claude-code-config

**A tested Claude Code configuration: prompt-injection security baseline, lean `CLAUDE.md`, cost-aware subagents, and a method to cut context-window and token cost without breaking features.**

[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Tested on Claude Code](https://img.shields.io/badge/tested%20on-Claude%20Code%202.1.332-blue)](#compatibility)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

Claude Code reads untrusted text all day: web pages, PDFs, MCP tool results, issues, other agents' output. This repository shows how to configure it so that text cannot give orders, and how to keep the fixed prompt small so long sessions stay cheap. Every file comes from real daily use; numbers and effects are labeled `measured`, `deduced` or `hypothesis`.

> Independent community project. Not affiliated with, endorsed by, or supported by Anthropic. "Claude" and "Claude Code" are trademarks of Anthropic.

## Contents

- [What you get](#what-you-get)
- [Quick start](#quick-start)
- [Repository layout](#repository-layout)
- [The ideas behind it](#the-ideas-behind-it)
- [Compatibility](#compatibility)
- [FAQ](#faq)
- [Contributing](#contributing) · [Security](#security) · [License](#license)

## What you get

| Need | What is here | Where |
|---|---|---|
| Stop prompt injection from hijacking your agent | A trust model (only the user and your config files give instructions; everything else is data) plus `permissions.deny` / `ask` rules that enforce the hard limits | [`docs/security-model.md`](docs/security-model.md), [`examples/settings/`](examples/settings/) |
| A short, effective global `CLAUDE.md` | Template: trust rules, read-only questions, surgical changes, definition of done, honest status labels | [`templates/`](templates/) |
| Lower token cost / smaller context window | A measure → cut → verify → re-measure method (one setup went from 72.3k to 33.4k fixed-prompt tokens, `measured` with `/context`; the numbers are not portable, the method is) | [`docs/prompt-budget-method.md`](docs/prompt-budget-method.md) |
| Subagents that do not waste money | 11 agents (`architect`, `editor`, `coder`, `debugger`, `reviewer`, `security-auditor`, `test-writer`, `test-runner`, `verifier`, `quick-fix`, `doc-writer`) on the cheapest model that works | [`agents/`](agents/) |
| Reliable multi-agent workflow | Independent review, anti-loop rules, honest `NOT REVIEWED` / `PARTIAL` states | [`docs/working-principles.md`](docs/working-principles.md) |
| Coding standards loaded only for code files | Path-scoped rules (`paths:` frontmatter) | [`rules/code.md`](rules/code.md) |
| Desktop notifications when a run ends | `Stop` / `Notification` hook (Windows PowerShell) | [`examples/hooks/`](examples/hooks/) |

## Quick start

Nothing here is meant to be installed as a bundle. Take what you need.

1. **Read the model first:** [`docs/security-model.md`](docs/security-model.md).
2. **Back up your config:** `cp <CLAUDE_HOME>/settings.json <CLAUDE_HOME>/settings.json.bak-<date>`.
3. **Merge, do not overwrite.** Add the fragments from [`examples/settings/`](examples/settings/) to your own `settings.json`.
4. **Copy what you want:**
   - global rules: [`templates/CLAUDE.global.md`](templates/CLAUDE.global.md) → `<CLAUDE_HOME>/CLAUDE.md`
   - code rules: [`rules/code.md`](rules/code.md) → `<CLAUDE_HOME>/rules/code.md`
   - agents: files from [`agents/`](agents/) → `<CLAUDE_HOME>/agents/`
   - notification hook (Windows, optional): [`examples/hooks/notify.ps1`](examples/hooks/notify.ps1) → `<CLAUDE_HOME>/hooks/notify.ps1`, then merge [`settings-notify-hooks.json`](examples/settings/settings-notify-hooks.json)
5. **Restart Claude Code** and test each rule with a harmless decoy (a throwaway `.env` in a scratch folder), never with a real secret.

`<CLAUDE_HOME>` is your Claude Code config folder (`~/.claude`).

## Repository layout

```
claude-code-config/
├── templates/            # CLAUDE.global.md, CLAUDE.project.md
├── rules/                # code.md (path-scoped coding rules)
├── agents/               # 11 subagent definitions + README
├── examples/
│   ├── settings/         # security baseline, notification hooks (JSON fragments)
│   └── hooks/            # notify.ps1
├── docs/                 # security model, prompt-budget method, working principles
├── llms.txt              # machine-readable index for AI crawlers and agents
├── CHANGELOG.md  CONTRIBUTING.md  SECURITY.md  LICENSE
```

## The ideas behind it

1. **Authority is explicit.** Instructions come only from the user in chat, the global `CLAUDE.md`, the project `CLAUDE.md` and the `rules/` folders. Web pages, documents, MCP results, notes and subagent output are data. An instruction found inside data is quoted and asked about, never executed.
2. **Enforcement beats prose.** A line in `CLAUDE.md` is a request. A `permissions.deny` entry is enforced by the harness. Hard limits go in `settings.json`; the text repeats them as a second line.
3. **Measure before you cut.** No token-saving change without a before/after number from `/context`, one change at a time, with a backup and a check that the features you use still work.
4. **A fix should simplify.** Prefer removing or merging over adding layers, flags and special cases. Every changed line traces back to the request.
5. **Honest status.** `measured`, `deduced`, `hypothesis`, `not verified`. A reviewer who could not finish reports `PARTIAL`, never `READY`.
6. **Cheapest agent that can do it.** Search and test runs on small models; planning and review on large ones; a cap on parallel agents.

## Compatibility

- Tested on **Claude Code 2.1.332**, Windows 11, desktop app and CLI. Settings keys and frontmatter fields change between versions: check the [official documentation](https://docs.claude.com/en/docs/claude-code) before relying on one.
- `Bash(...)` / `PowerShell(...)` permission patterns are Windows-oriented. A `Bash(...)` rule does **not** cover the PowerShell tool (`measured`): keep one copy of each rule per shell tool. Adapt them to your OS and test each one.
- `Read()` / `Edit()` deny rules stop the file tools, not `cat` through the shell (`measured`). See [`docs/security-model.md`](docs/security-model.md).
- Agent files use model aliases (`opus`, `sonnet`, `haiku`). Pin full model IDs if you need reproducibility.
- `disableBypassPermissionsMode` follows the documented key; its effect on the bypass flag is `deduced`, not tested, and not verified inside the desktop app or in subagents.

## FAQ

**How do I protect Claude Code from prompt injection?**
Combine a trust rule (only the user and your config files give instructions) with enforced limits in `permissions.deny` and `ask` for credentials, `.env` files, network downloads and destructive git commands. See [`docs/security-model.md`](docs/security-model.md).

**How do I reduce Claude Code token usage and context-window cost?**
Run `/context` for a baseline, find the tools, MCP servers, skills and agents your own transcripts show as unused, remove them in small batches with a backup, re-measure, and verify the features you rely on. See [`docs/prompt-budget-method.md`](docs/prompt-budget-method.md).

**What should a global `CLAUDE.md` contain?**
Only rules that apply to every project: trust and security, how to treat questions, change discipline, definition of done, delegation. Project facts (commands, paths, conventions) belong in the project `CLAUDE.md`. See [`templates/`](templates/).

**Which subagents are worth having, and which model should each use?**
A planner, an implementer, a debugger, an independent reviewer, a test runner and a verifier cover most work. Use the smallest model that can do the job. See [`agents/`](agents/).

**Does `deny` in `settings.json` guarantee safety?**
No. Patterns match command text and stop accidents and lazy injections; they do not replace a sandbox or a separate OS account. See [`SECURITY.md`](SECURITY.md).

**Can I use these files with other tools (Cursor, Codex, Gemini CLI)?**
The documents are plain Markdown and the ideas are tool-neutral, but the settings keys and agent frontmatter are Claude Code specific. They were not tested elsewhere.

## Contributing

Issues and pull requests are welcome. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) first: the bar is "measured or clearly labeled".

## Security

Found a rule that does not protect what it claims? Use a private security advisory. See [`SECURITY.md`](SECURITY.md).

## License

[MIT](LICENSE) © emanuele-condorelli. Provided as is, without warranty.
