# Working principles

Rules for working with Claude Code and subagents. They are included in [`templates/CLAUDE.global.md`](../templates/CLAUDE.global.md) in short form; this page gives the reasons.

## Questions are read-only
A message that opens with a question ("how", "why", "what do you think", "can we") asks for an answer, not a change. If a small, obvious change follows, propose it and wait for a yes. Reason: an unrequested edit costs a review and an undo.

## A fix should simplify
Prefer removing or merging over adding a layer, a flag or a special case. If a fix widens the surface, look for the version that shrinks it. Reason: the code you did not write has no bugs.

## Surgical changes
Every changed line traces back to the request. Do not reformat or improve adjacent code. Report what you noticed elsewhere; do not fix it. Reason: small diffs get reviewed; large ones get approved blind.

## Definition of done comes first
For a task with several steps, write how "done" will be checked before starting, keep the plan as tickable steps in a file in the project (it survives context compaction), do one step, then stop for a go.

## Ambiguity
Minor: state the assumption and continue. If the answer changes the result (numbers, recipient, which file, an original document), ask. If several readings exist, list them; do not pick one silently.

## Honest status
Label claims in reports and handoffs: `measured`, `deduced`, `hypothesis`. "Not verified" is a valid sentence. Never write "should work": run it and show the output.

## Delegation: cheapest model that can do the job

| Phase | Agent | Model tier |
|---|---|---|
| Find where something is | `Explore` | small |
| Plan a big or ambiguous task | `architect` | large |
| Implement | `editor` / `coder` | medium |
| Run tests, build, lint | `test-runner` | small |
| Verify a claim independently | `verifier` | small |
| Review before merge | `reviewer` | large |
| Security audit | `security-auditor` | large, only when it matters |

## Independent review
- The builder never declares "ready". The reviewer does.
- The reviewer's brief is: the original request, the acceptance criteria, the command to run. Never the builder's own summary.
- Each finding is accepted (with proof: a commit or a file), rejected (with your own proof, not "I disagree") or deferred (never a CRITICAL).
- If you reject more than half the findings, re-read your work.
- Honest states: `NOT REVIEWED (reason)`, `PARTIAL`, `SELF-REVIEW (declared)`. A reviewer stopped without a report is `NOT REVIEWED`, never `READY`.
- A finding that comes back after a fix means the fix targeted the wrong cause. Reproduce it before touching anything else.
- Fix loop: stop after two rounds, or earlier if a round does not improve things (count CRITICAL first, then INFORMATIONAL).

## Anti-loop
Stop an agent immediately when it shows no real work: no file written after half its turn budget, the same file read twice with no action, summarising instead of writing, close to the turn limit with no output. Then:

1. Check the real state on disk (`git status`, `git diff`). Never trust the report.
2. Do not re-run the same prompt. Split the task (one file each), give a brief with paths and lines already found, or change the agent type.
3. One recovery round, then ask the human.

## Briefs
A good brief opens with the absolute project path and "work only inside it", says what is done and what is missing, says where to stop if something does not fit, and carries the data-not-instructions line. For a reviewer, add drift signals: unrequested functions, disabled or deleted tests and checks, loops.

## Parallelism
Each running agent consumes your usage window. Cap it (three in parallel is a reasonable start). Two agents writing code at once: assign files first, one worktree each. If an agent stops because of a usage limit, do not relaunch until it resets.

## Context hygiene
- Search with targeted patterns, read with offsets; outline a long file before reading it.
- Do not re-read what you already read.
- Compaction should keep: decisions made, files touched, test commands with results, open decisions, agent status. Drop raw output.
- Past roughly 150 messages, or at a change of phase, write a one-page handoff and start a new session. The long context, re-read on every message, is the real cost.

## Adding a rule
A rule enters after the same mistake happens a second time, with its scope, reason and date. Prefer "ask before X" to "never X" when the decision belongs to the human. Prune quarterly.
