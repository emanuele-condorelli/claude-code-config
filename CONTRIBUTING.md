# Contributing

Thanks for helping. This repo is small on purpose: every file has to earn its place.

## The bar

A change is accepted when it is **measured** or **clearly labeled**:

- A new rule or agent: say what failure it prevents, how you saw that failure, and how you checked the fix.
- A number (tokens, cost, latency): give the command, the Claude Code version and the OS. Label it `measured`, `deduced` or `hypothesis`.
- A security rule: test it with a harmless decoy and describe the test. Never paste real secrets, tokens or personal paths.

## What fits

- Fixes to wrong or outdated statements (include the version where it changed).
- Ports of the Windows-oriented patterns to macOS and Linux, tested.
- Shorter wording that keeps the same meaning.
- New, generic agents or rules that pass the bar above.

## What does not fit

- Personal setups: project-specific agents, private paths, company or customer names.
- Cut lists of tools or MCP servers. They depend on your setup; the method belongs here, the list does not.
- Unverified claims presented as facts.

## Pull request checklist

- [ ] One logical change per PR.
- [ ] Placeholders only (`<CLAUDE_HOME>`, `<PROJECT_DIR>`), no real paths, names, hosts or keys.
- [ ] JSON fragments parse (`node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'))" <file>`).
- [ ] `CHANGELOG.md` updated.
- [ ] Claims labeled, or marked not verified.
