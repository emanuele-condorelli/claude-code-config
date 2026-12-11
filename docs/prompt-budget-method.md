# Prompt budget method

Every message you send carries a fixed prompt: system text, tool definitions, MCP tools, skill and agent listings, your `CLAUDE.md` files. In one setup this was **72.3k tokens** before the first word (`measured` with `/context`). After the steps below it was **33.4k** (`measured`).

Those numbers are not portable. Your tool set, MCP servers and skills differ. **The method is what transfers.** This document gives the method and the reasoning, not a list of what to cut.

## Principles

1. **Measure before you cut.** No change without a before/after number from the same command.
2. **Cut by evidence of use, not by feeling.** A tool is a candidate when it costs tokens and your own history shows it unused.
3. **One change at a time, with a backup.** You must be able to say which change caused which delta, and undo it.
4. **A cut is only done when you verified what depended on it.** Token savings do not count if a feature broke.
5. **Cutting is not a security measure.** Do not remove a control to save tokens; do not keep a tool for "safety" that a deny rule already covers.
6. **Fixed cost is mostly cache.** A stable prefix is cheap per message. The real cost is long sessions that re-read a growing context, so splitting a session early matters as much as trimming the prefix.

## Steps

### 1. Baseline
Run `/context` in a fresh session in an empty folder. Record: total, and each category (system prompt, system tools, MCP tools, skills, agents, memory files). Save it as a table. This is your reference.

### 2. Find what you never use
Count tool calls by name from your own session transcripts. Example (Git Bash / POSIX shell; transcripts live under `<CLAUDE_HOME>/projects/`; prints tool names and counts only):

```sh
cd <CLAUDE_HOME>/projects && find . -name '*.jsonl' -mtime -30 -print0 \
  | xargs -0 grep -ho '"type":"tool_use","id":"[^"]*","name":"[^"]*"' \
  | sed 's/.*"name":"//; s/"$//' | sort | uniq -c | sort -rn
```

Tested on Claude Code 2.1.332. The transcript format can change; if the count is empty, inspect one line of a transcript and adjust the pattern.

**Check the count before you trust it.** An earlier version of this command used `[A-Za-z0-9_]*` for the name and silently dropped every tool with a hyphen in its name, which includes many MCP tools (for example `mcp__<server-with-hyphen>__<tool>`). In one setup that hid 8.3% of the calls (`measured`: 27,262 counted instead of 29,736) and made heavily used MCP servers look unused. Two sanity checks:

1. The total must match an independent count, e.g. `grep -o '"type":"tool_use"' ... | wc -l` over the same files.
2. Every MCP server you know you used this month must appear in the list. If one is missing, the pattern is wrong; do not cut it.

Read the tail of that list. Candidates: tools with zero calls over a period that covers your normal work (weeks, not days), MCP servers you stopped using, skills you never invoke, agents for projects you no longer touch.

### 3. Classify each candidate

| Class | Action |
|---|---|
| Zero use, no feature depends on it | Remove from the prompt |
| Zero use, but a feature you want might call it | Keep until step 5 proves otherwise |
| Used rarely, expensive | Load on demand (separate config, launched only when needed) |
| Used often | Keep |

### 4. Cut in small batches, with a rollback
- Back up the file you change (`settings.json.bak-<date>`).
- Remove by editing config: uninstall unused MCP servers and plugins; set rarely-needed skills to invocable-by-user-only; move project-specific agents into the project that uses them.
- For built-in tools you never call, check in the docs which mechanism your version supports for hiding a tool from the prompt, and what side effects it has. One mechanism, a `permissions.deny` entry with the bare tool name, was observed to remove the tool definition from the prompt (`measured` in one setup). Whether it is right for you depends on your version and on step 5.
- Restart, run `/context` again, record the new number.

### 5. Verify what depended on it
This is the step people skip. Write the checklist **before** cutting, from the features you actually use:

- Every workflow you run weekly still works end to end (open a project, run a subagent, run a review).
- The desktop app / IDE features that sit next to the model (panes, worktrees, notifications, scheduled tasks) still work. They may or may not rely on model-callable tools: do not assume, try them.
- Hooks still fire. Subagents still start.

If a feature is missing, restore only the entry that feeds it. Do not revert the whole batch.

Label the result honestly: *works / broken / not tested*. "Not tested" stays in your notes until it is.

### 6. Re-measure and write it down
Keep a short log: date, change, tokens before, tokens after, what was verified, what was not. A saving you cannot reproduce is an anecdote.

### 7. Review on a schedule
Quarterly: remove what the model now does right without being told (rules), what you stopped using (servers, skills), and re-run step 1. Rules grow back if nobody prunes them.

## Reasoning behind the order

- Measure first because intuition about token cost is usually wrong. `CLAUDE.md` was estimated at +870 tokens per request and measured at +1,550 (`measured`).
- Verify after cutting because the cost of a broken feature is paid later and silently.
- Keep rules short because every line is paid on every message. A rule that earns its keep names its scope, its reason and its date.

## Things to avoid

- Cutting by popularity ("everyone removes X").
- Batching ten changes and then wondering which one broke something.
- Publishing or copying someone else's cut list. Their tools are not yours.
- Reporting a saving without saying what was not verified.
