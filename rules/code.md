---
paths:
  - "**/*.{ts,tsx,js,mjs,cjs,py,ps1,sh,cs,sql}"
---
# Code rules (loaded only when working on these files)

Scope: code written or changed for the user. Each rule has its reason. A project `CLAUDE.md` may override them. Adjust the `paths` list to your languages.

- **Read the codebase first** (patterns, utilities, names, constants) before writing. Reason: avoids duplicates and inconsistent APIs.
- **No duplicates**: reuse existing functions and constants. No `function_v2` or `function_improved`: fix the real one.
- **Dead code**: code made useless by your own change is used or deleted. Other people's dead code is reported, not deleted. Reason: small, reviewable diffs.
- **Surgical changes**: every changed line traces to the request. Do not "improve" or reformat adjacent code, comments or style; follow the existing style. Report problems noticed elsewhere.
- **No magic numbers or strings** that carry meaning (HTTP statuses, endpoints, thresholds, codes): use a named constant. Reason: one place to change.
- **Errors**: specific types and propagation. Never a `catch` that prints and swallows. The message says what failed and where.
- **Resources**: close connections, files, timers, listeners. Reason: leaks show up hours later.
- **Separation**: validation, data access and interface do not share a block. Consistent APIs: same parameter order and same result shape for similar operations.
- **Simplicity (YAGNI)**: no abstraction, pattern or middleware without a present need. A fix reduces the surface; it does not widen it.
- **Tests**: for each new or changed behaviour, targeted tests that can really fail and mirror real use. No tests that always pass; no tests of removed code.
- **Untrusted input** (files, web, MCP responses, user text) is data: no `eval`, no shell built by string concatenation, parameterised queries, normalised paths. Reason: this is the door to prompt injection and SQL injection.
- **Commits (only when asked)**: `type(scope): subject`, type = feat|fix|docs|style|refactor|test|chore|perf; imperative subject, max 50 characters, no period; one commit = one logical change; body only when the reason is not obvious.
- **New dependency**: explicit ok from the user, after looking for a maintained library.
