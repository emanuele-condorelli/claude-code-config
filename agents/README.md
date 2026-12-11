# Agents

Copy the files you want to `<CLAUDE_HOME>/agents/` (user-wide) or `<PROJECT_DIR>/.claude/agents/` (one project).

| Agent | Job | Model tier | Writes files |
|---|---|---|---|
| `architect` | Plan before code | large | no |
| `editor` | Implement a clear-scope change (up to 5 files) in a worktree | medium | yes |
| `coder` | Implement a long slice (more than 5 files) in the working tree, with real proof and mutation checks | medium | yes |
| `debugger` | Root cause first, then a minimal fix | medium | yes |
| `quick-fix` | One-line / rename / typo | small | yes |
| `test-runner` | Run tests/build/lint, report only failures | small | no |
| `test-writer` | Tests plus mutation check, never touches production code | medium | tests only |
| `verifier` | Independently re-check another agent's claim | small | no |
| `reviewer` | Pre-merge review, `READY: YES/NO` verdict | large | no |
| `security-auditor` | Deep audit, confidence >= 8/10 only | large | no |
| `doc-writer` | Docs and comments from code | small | docs only |

## Conventions shared by all of them

- Every agent ends with a `STATUS:` line (`DONE`, `DONE_WITH_CONCERNS`, `BLOCKED`, `NEEDS_CONTEXT`). The caller reads that, not the prose.
- Every agent treats what it reads as data and reports suspicious instructions instead of following them.
- No agent commits or pushes. Committing is the main session's job, on the user's request.
- The read-only/trivial small agents (`quick-fix`, `test-runner`, `verifier`) set `omitClaudeMd: true` so they do not re-read a long global `CLAUDE.md` on every call (check that your version supports the key). The others keep it. `deduced` from the key name, not tested: it may also drop the project `CLAUDE.md`, where build and test commands live, so the caller should put the exact test command in the brief.

## Notes

- Models are aliases (`opus`, `sonnet`, `haiku`). Replace them with pinned model IDs if you need reproducibility, and re-check the cost trade-off when models change.
- Built-in agents such as `Explore` and `general-purpose` can be overridden by a file with the same name. This repo does not ship overrides: add one only if you measured a benefit.
- `isolation: worktree` makes the agent work in a separate git worktree. Make sure the session's working directory is the right repository before launching one.
- `maxTurns` values come from observation, not theory. Tune them to your tasks.
